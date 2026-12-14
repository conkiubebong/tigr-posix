# Processes

Names on this page come from `posix_proc` unless noted. For a higher-level command API (PATH look-up, captured output, timeouts) see the module [tigr-process](https://github.com/conkiubebong/tigr-process).

## Start a program

Fill a `PosixSpawn` and pass it to `posix_spawn_process`.

| `PosixSpawn` field | Meaning |
|---|---|
| `path` | file to execute; there is no `PATH` search |
| `argv` | argument list including `argv[0]` |
| `envp`, `use_env` | `"NAME=value"` entries, used only when `use_env` is True; otherwise the child inherits |
| `cwd` | directory to change to in the child (`""` keeps it); a relative `path` is then resolved there |
| `stdin_fd`, `stdout_fd`, `stderr_fd` | descriptors installed as 0, 1 and 2; -1 keeps the caller's |
| `new_pgroup` | the child leads a new process group |
| `new_session` | the child calls `setsid` |
| `pdeathsig` | signal the child gets when the caller dies (forces the fork path) |
| `use_fork` | use `fork` + `execve` instead of libc `posix_spawn` |

The result is `PosixSpawned`: `pid` and `err == 0`, or `err` (an errno) and `stage`, the step that failed. An exec failure such as `ENOENT`, `EACCES` or `ENOEXEC` comes back as `err`. On success the caller must `posix_waitpid` the child.

```tigr
from posix import posix_pipe2, posix_close, posix_read_all, posix_utf8_text, posix_error_text, PosixPipe, PosixBytes
from posix_proc import PosixSpawn, PosixSpawned, PosixWait, posix_spawn_process, posix_waitpid, posix_wait_status_text
from posix_const import O_CLOEXEC


def main() -> None:
    p: PosixPipe = posix_pipe2(O_CLOEXEC)
    sp: PosixSpawn = PosixSpawn("/usr/bin/uname")
    sp.argv = ["uname", "-r"]
    sp.stdout_fd = p.write_fd
    r: PosixSpawned = posix_spawn_process(sp)
    posix_close(p.write_fd)
    if r.err != 0:
        print(posix_error_text(r.err))
    else:
        out: PosixBytes = posix_read_all(p.read_fd, 4096)
        w: PosixWait = posix_waitpid(r.pid, 0)
        print(posix_utf8_text(out.data))
        print(posix_wait_status_text(w))    # exit status: 0
    posix_close(p.read_fd)


main()
```

The child starts with an empty signal mask and `SIGPIPE` at its default. No shell is started.

`posix_spawn_fork(spec)` is the fork path on its own. `posix_fork()`, `posix_execve(path, argv, envp)` and `posix_execv(path, argv)` are the raw calls; the exec functions return only on failure.

## Exit

- `posix_exit(code)`: exit(3), flushes and runs exit handlers.
- `posix_exit_now(code)`: `_exit(2)`, for a forked child that could not exec.

## Wait

`posix_waitpid(pid, flags)` returns `PosixWait`: `err`, `pid`, `status`, `exited`, `code`, `signaled`, `signal`, `core`, `stopped`, `continued`. With `WNOHANG` and nothing to report, `pid` and `err` are 0. `posix_decode_wait_status(status)` decodes a raw status, and `posix_wait_status_text(w)` prints it as Rust does (`signal: 9 (SIGKILL)`).

## Groups, sessions and identity

`posix_getpgid(pid)`, `posix_setpgid(pid, pgid)`, `posix_getsid(pid)`, `posix_setsid()`, `posix_setuid(uid)`, `posix_setgid(gid)`, `posix_set_pdeathsig(sig)`, `posix_get_pdeathsig()`, and `posix_unshare(flags)` with `CLONE_NEW*`.

## Process tree

| Function | Gives |
|---|---|
| `posix_proc_pids()` | process ids in `/proc` |
| `posix_proc_info(pid)` | `PosixProcInfo`: `ok`, `pid`, `ppid`, `pgrp`, `session`, `state`, `comm` |
| `posix_parse_proc_stat(text)` | the same from the text of `/proc/<pid>/stat` |
| `posix_is_digits(s)` | True for a non-empty string of ASCII digits |
| `posix_proc_children(pid)` | direct children |
| `posix_proc_descendants(root)` | all descendants, nearest first |
| `posix_kill_tree(root, sig)` | signal `root` and every descendant; returns how many were signalled |

`posix_kill_tree` sends `SIGSTOP` level by level before looking for the next, so nothing can fork away or be re-parented while the tree is walked, then signals everyone and continues the stopped processes. It also finds a descendant that called `setsid`. `posix_proc_descendants` alone does not find a process whose parent has already died. Both read `/proc/<pid>/stat` of every process, so do not call them in a tight loop.
