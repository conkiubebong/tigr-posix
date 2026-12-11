# tigr-posix

Thin, safe Linux bindings for Tigr programs, written over libc with the FFI: file descriptors,
`stat`, directories, pipes, `poll`, starting programs (`posix_spawn`, or `fork` + `execve`), `waitpid`,
signals (`kill`, masks, `signalfd`), `ioctl`, `mount`, `umask`, ids, environment, clocks, random bytes,
and `errno` with messages. The unsafe parts (native buffers, C strings, `char *[]` arrays, raw
structures) live inside the wrappers: a caller sees ints, strings, lists and small classes.

Modelled on Rust [`libc`](https://github.com/rust-lang/libc) and [`nix`](https://github.com/nix-rust/nix),
and Go [`golang.org/x/sys/unix`](https://github.com/golang/sys) and `syscall`. Licensed MIT or Apache-2.0.
See "Origin".

```sh
daomai install tigr-posix
daomai build app.tg --target=linux-x64 -o app        # a dynamically linked ELF that loads libc.so.6
```

Imports: `posix` (descriptors, files, stat, directories, ids, time, environment, ioctl, mount),
`posix_proc` (processes, signals, wait, process tree), `posix_const` (constants, generated from the
system headers). No dependencies. **Verified: linux-x64** (WSL2 Debian 13, glibc 2.41, kernel 6.18).
Not supported and not tested: aarch64 (structure layouts differ), musl (the library is `libc.so.6`),
macOS, Android, Windows (the files cannot run there).

## Conventions

* A call that returns a number gives the result when it is `>= 0` and `-errno` when it failed, like a raw
  Linux system call: `fd = posix_open(...)`, `if fd < 0: print(posix_error_text(-fd))`. No exceptions.
* A call that needs more than one answer returns a small class with an `err` field (`0` = success):
  `PosixStat`, `PosixStr`, `PosixBytes`, `PosixDir`, `PosixPipe`, `PosixWait`, `PosixSpawned`...
* `EINTR` is retried inside the wrapper (as Go's `syscall` callers do), so a signal never shows up as an error.
* Bytes are `list[int]` (values 0 to 255), text is `str` encoded as UTF-8 at the boundary; `posix_utf8_text`
  decodes like Rust's `from_utf8_lossy`.
* Every native block is allocated (libc `calloc`) and freed inside the call that needs it. The few
  functions that hand out an address say so (`posix_alloc` / `posix_free`, `posix_environ_block`).
* Errors in the library's own arguments (a NUL in a path, an empty variable name) are `-EINVAL`, never a crash.

## API

| Task | Functions |
| --- | --- |
| errno | `posix_errno`, `posix_errno_name(2)` = `"ENOENT"`, `posix_strerror`, `posix_error_text` = `"No such file or directory (os error 2)"`, `posix_libc_strerror`; `E*` constants, `POSIX_ERRNO_NAMES`, `POSIX_ERRNO_MESSAGES` |
| Descriptors | `posix_open`, `posix_close`, `posix_read`, `posix_read_keep` (read, keep only the first n bytes: bounded capture), `posix_write`, `posix_write_all` (waits on a non-blocking fd), `posix_read_all`, `posix_lseek`, `posix_dup`, `posix_dup2`, `posix_dup3`, `posix_pipe2`, `posix_fcntl`, `posix_set_nonblock`, `posix_set_cloexec`, `posix_fsync`, `posix_fdatasync`, `posix_ftruncate`, `posix_flock`, `posix_isatty`, `posix_poll`, `posix_wait_fd`, `posix_bytes_available` |
| Paths | `posix_stat`, `posix_lstat`, `posix_fstat` (`statx`, 64-bit sizes, nanosecond times, birth time when the file system has it), `posix_statfs`, `posix_read_dir` (sorted like `os.ReadDir`, with entry kinds and inodes), `posix_mkdir`, `posix_rmdir`, `posix_unlink`, `posix_rename`, `posix_link`, `posix_symlink`, `posix_readlink`, `posix_realpath`, `posix_chmod`, `posix_fchmod`, `posix_chown`, `posix_truncate`, `posix_access`, `posix_exists`, `posix_getcwd`, `posix_chdir`, `posix_umask` |
| Host | `posix_getpid`, `getppid`, `getuid`, `geteuid`, `getgid`, `getegid`, `posix_gethostname`, `posix_uname`, `posix_clock_ns`, `posix_now_ms`, `posix_sleep_ms`, `posix_sleep_ns`, `posix_getrandom` |
| Environment | `posix_getenv`, `posix_setenv`, `posix_unsetenv`, `posix_environ` (the real `environ`, found with `dlsym`), `posix_environ_block` |
| Start a program | `PosixSpawn` + `posix_spawn_process` (libc `posix_spawn`, or `posix_spawn_fork`: cwd, environment or inherited, stdin/stdout/stderr descriptors, new process group or session, parent-death signal; an exec failure comes back as the errno), `posix_fork`, `posix_execve`, `posix_execv`, `posix_exit`, `posix_exit_now` |
| Wait | `posix_waitpid` -> `PosixWait` (`exited`/`code`, `signaled`/`signal`/`core`, `stopped`, `continued`), `posix_decode_wait_status`, `posix_wait_status_text` (Rust's text: `signal: 9 (SIGKILL)`) |
| Signals | `posix_kill`, `posix_killpg`, `posix_raise`, `posix_sigmask`/`sigblock`/`sigunblock`/`sigblocked`/`sigpending`, `posix_signal_ignore`/`default`/`is_ignored` (the sigaction subset a Tigr program can use: it cannot give libc a function to call), `posix_signalfd` + `posix_signalfd_read` (receive a signal from a descriptor), `posix_signal_name`, `posix_strsignal` |
| Processes | `posix_getpgid`, `setpgid`, `getsid`, `setsid`, `setuid`, `setgid`, `set_pdeathsig`, `get_pdeathsig`, `posix_unshare`; from `/proc`: `posix_proc_info`, `posix_proc_pids`, `posix_proc_children`, `posix_proc_descendants`, `posix_kill_tree` |
| ioctl, mount | `posix_ioctl`, `posix_get_winsize`, `posix_set_winsize`; `posix_mount`, `posix_umount` |

## Example

```python
from posix import *
from posix_proc import *
from posix_const import *

# run `uname -r`, read its output through a pipe, learn how it ended
p: PosixPipe = posix_pipe2(O_CLOEXEC)
sp: PosixSpawn = PosixSpawn("/usr/bin/uname")
sp.argv = ["uname", "-r"]
sp.stdout_fd = p.write_fd
r: PosixSpawned = posix_spawn_process(sp)
if r.err != 0:
    print(posix_error_text(r.err))          # e.g. "No such file or directory (os error 2)"
else:
    posix_close(p.write_fd)
    out: PosixBytes = posix_read_all(p.read_fd, 4096)
    w: PosixWait = posix_waitpid(r.pid, 0)
    print(posix_utf8_text(out.data), posix_wait_status_text(w))     # "6.18.58.1-microsoft-standard-WSL2" "exit status: 0"
```

A signal arrives as data:

```python
posix_sigblock([SIGUSR1])
fd: int = posix_signalfd([SIGUSR1], SFD_NONBLOCK | SFD_CLOEXEC)
posix_wait_fd(fd, POLLIN, 1000)             # sleep until it comes (or 1 s)
info: PosixSigInfo = posix_signalfd_read(fd)
print(info.signo, info.pid)
```

## Design

* **Ints in, ints out.** The Linux back end of DaoMai 0.2.4 cannot pass `list[u8]` or `str` to a C function
  (the first crashes, the second does not compile), so every extern takes plain ints; buffers are libc
  `calloc` blocks filled and read with `mem.read_*` / `mem.write_*` (`mem.alloc` crashes on Linux). That is
  the design of `tigr-net`'s Linux layer and `tigr-serial`, reused here, and it is the "safe" part: no caller
  ever sees an address except through the two or three functions that say so.
* **Generated constants.** `posix_const.tg` is printed by `tools/gen_const.c` from the system headers, so
  no value is typed by hand: errno (+ the 133 glibc messages, checked against `strerror` at run time), signal
  numbers and names, `O_*`, `S_*`, `POLL*`, `AT_*`, `MS_*`, `ioctl` requests, `CLONE_*`, `POSIX_SPAWN_*`. Structure
  layouts used by the code are asserted by `tests/layout_check.c` (`_Static_assert` against the headers).
* **`statx`, not `stat`.** One layout on every glibc since 2.28, 64-bit everything, nanoseconds, birth time.
* **`posix_spawn` first, `fork` second.** `posix_spawn` shares memory with the child until `exec`, so a
  program with a 100 MB heap still starts a child in about 1 ms (the `fork` path took 3.4 ms there, and grows
  with the heap). Two details found by testing: the FFI binds an unversioned symbol to the *oldest* glibc
  version, and `posix_spawn@GLIBC_2.2.5` runs a file with no `#!` through `/bin/sh` while the 2.15 version C programs
  get reports `ENOEXEC`. A Tigr program must not start a shell behind your back, so `posix_spawn_process` peeks at
  the first bytes and sends every file that is not an ELF binary or a `#!` script (and any relative path
  combined with a `cwd`) down the `fork` path, which calls `execve` itself and reports `ENOEXEC`. It also
  handles `pdeathsig`. The `fork` path works as Go's `forkExec`: set up with system calls only, report the
  child's errno through a close-on-exec pipe, reap the child on failure.
* **The child starts clean:** an empty signal mask and `SIGPIPE` back at its default (Rust does the same; a parent
  that ignores `SIGPIPE` would otherwise hand that to every child). Descriptors are close-on-exec; a source
  descriptor numbered 0 to 2 is duplicated above 2 first so the `dup2`s cannot overwrite each other.
* **`posix_kill_tree`** stops each level of descendants (`SIGSTOP`) before looking for the next, so
  nothing can fork away or be re-parented to `init` while the tree is walked; then it signals everyone and
  continues the stopped ones (so `SIGTERM` is delivered). A process group (`new_pgroup`, `posix_killpg`) is
  the cheap way; the tree also catches a grandchild that called `setsid`.
* **Signals as data.** No handler functions exist in Tigr, so `posix_signal_ignore` / `default` set the only two
  dispositions a program can, and `signalfd` turns delivery into a readable descriptor that `poll` can wait on with
  sockets and pipes.
* **No hidden global state** except `posix_setenv`'s effect on `environ` (it is libc's) and the process-wide
  dispositions you set yourself.

## Compiler gaps found (DaoMai 0.2.4, Linux target)

Minimal reproductions of every one are in the ecosystem notes (`compiler-gaps-posix.md`) and are copied in
`tests/gaps/`. Worked around here: `mem.alloc` crashes; a `list[u8]` argument of an extern crashes; a `str`
argument of an extern does not compile; no tuples, floats (so no `time.monotonic()`), module `global` writes,
virtual calls, `bytearray(n)`, `resize`, `mem.copy`, `mem.address_of`; `try/except` does not catch a trap;
an uncaught error and `sys.exit(7)` leave the process status at 0 (use `posix_exit`); unversioned symbol binding
picks the oldest glibc version (see above).

## Limits

* Linux x86-64 and glibc 2.29 or newer (`statx` needs 2.28; `posix_spawn_file_actions_addchdir_np` 2.29;
  `dlsym` in `libdl.so.2`, which every glibc ships). Debian 10, Ubuntu 20.04, RHEL 8.2 and later.
* Single threaded, like every Tigr program: `setenv`, `unshare(CLONE_NEWUSER)` and `fork` are used on that
  assumption.
* A signal handler cannot be a Tigr function. `posix_read` and `posix_write` move at most 1 MiB per call.
* `posix_environ` and the child environment use libc's `environ`; a program that edits the memory of `environ`
  directly is outside the contract.
* `posix_proc_descendants` scans `/proc` (about 50 microseconds per process); do not call it in a tight loop.
* Not wrapped: sockets (see `tigr-net`), `epoll`, `inotify`, `mmap`, `io_uring`, capabilities, `seccomp`,
  `setrlimit`, `chroot`, `sysinfo`. Add them in this module when something needs them.

## Tests

```sh
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Daomai <path to daomai.exe>
```

`tests/test_posix.tg` is built with `--target=linux-x64` and run in WSL Debian: **360 checks, 0 failures**
(errno table equal to libc's `strerror` for all 133 errors; files, descriptors, pipes with capacity and `EPIPE`,
`flock`, `poll`, paths, `stat` / `lstat` / `fstat` equal to coreutils `stat` (size, mode, links, ids, inode,
blocks, nanosecond mtime, device numbers), directories equal to `LC_ALL=C ls -A` for 1,500 entries and
non-ASCII names, ids equal to `id`, `uname` and `hostname` equal to the commands, environment, clocks,
`getrandom`, signal masks, pending signals and `signalfd`, wait status decoding for every case, children that
exit / are killed / are stopped and continued, both spawn paths with cwd, environment, redirected descriptors, groups,
sessions, a clean child, every failure errno, `pdeathsig`, `fork` + `execve`, the process tree and `kill_tree`,
`ioctl` window size on a pty, and a real `mount` / remount read-only / `umount` of a tmpfs inside a user namespace;
as an ordinary user `mount` gives `EPERM`). `tests/layout_check.c` passes with gcc.

Not tested: running as root, other distributions or glibc versions, aarch64.

## Origin

* Rust `libc` (https://github.com/rust-lang/libc, MIT or Apache-2.0) and `nix` (https://github.com/nix-rust/nix, MIT):
  names of constants and structures, the shape of the safe wrappers. Read from the repositories in 2026-12.
* Go `golang.org/x/sys/unix` (https://github.com/golang/sys) and `syscall` / `os/exec`
  (https://github.com/golang/go), BSD-3-Clause: constant tables, wait status macros, the `forkExec` sequence.
* The values themselves come from the system headers through a C compiler (`tools/gen_const.c`), not from either project.

The upstream licence texts are in `LICENSE-UPSTREAM`. No code is copied: the library is written for Tigr
over libc, following those designs.
