# Conventions

## Results and errors

- A function that returns a number gives the result when it is `>= 0` and `-errno` when it failed, like a raw Linux system call.
- A function that needs more than one answer returns a small class with an `err` field (`0` means success): `PosixStat`, `PosixStatfs`, `PosixStr`, `PosixBytes`, `PosixDir`, `PosixPipe`, `PosixUname`, `PosixWinsize`, `PosixWait`, `PosixSpawned`, `PosixSigInfo`.
- No exceptions are raised for a failed call.
- The wrappers for open, read, write, dup3, flock, poll, the one-path and two-path calls, statx, nanosleep and waitpid retry `EINTR`. `posix_close` treats `EINTR` as success, because the descriptor is gone either way. Other wrappers report it.
- A NUL character in a path, or an empty or malformed environment variable name, is refused with `EINVAL`. `posix_execve` and `posix_execv` check only the path; a NUL inside an argument cuts it.

```tigr
from posix import posix_open, posix_errno_name, posix_strerror, posix_error_text
from posix_const import O_RDONLY


def main() -> None:
    fd: int = posix_open("/no/such/file", O_RDONLY, 0)
    if fd < 0:
        print(posix_errno_name(-fd))    # ENOENT
        print(posix_strerror(-fd))      # No such file or directory
        print(posix_error_text(-fd))    # No such file or directory (os error 2)


main()
```

| Function | Gives |
|---|---|
| `posix_errno()`, `posix_set_errno(e)` | read and set the errno of the last libc call |
| `posix_errno_name(e)` | the name, such as `"ENOENT"` (`"OK"` for 0, `"E<number>"` if unnamed) |
| `posix_strerror(e)` | glibc's message from the generated table |
| `posix_error_text(e)` | the message followed by `(os error N)`, as Rust prints it |
| `posix_libc_strerror(e)` | the message libc itself returns in the process locale |

## Bytes and text

Bytes are `list[int]` with values 0 to 255. Text is `str`, encoded as UTF-8 at the boundary.

| Function | Gives |
|---|---|
| `posix_utf8_bytes(s)` | UTF-8 bytes of a string |
| `posix_utf8_text(b)` | text from bytes; a bad sequence becomes U+FFFD (Rust's `from_utf8_lossy`) |

## Native memory

The wrappers allocate and free their own native blocks. These functions hand out or read addresses, for calls such as `posix_ioctl`:

| Function | Use |
|---|---|
| `posix_alloc(n)` | zeroed block from libc `calloc`; 0 when memory is exhausted |
| `posix_free(p)` | release it |
| `posix_put(addr, data, off, n)`, `posix_get(addr, n)` | copy bytes to and from native memory |
| `posix_cstr(s)` | NUL-terminated UTF-8 copy (free it) |
| `posix_has_nul(s)` | True if the string holds a NUL |
| `posix_strlen(addr)`, `posix_str_at(addr)` | length and text of a C string |
| `posix_str_array(items)` | a `char *[]` for `execve`, in one block (one `posix_free`) |

## Constants (`posix_const`)

`posix_const` is printed by `tools/gen_const.c` from the Linux x86-64 system headers. It holds:

- errno values (`E*`), `POSIX_ERRNO_NAMES`, `POSIX_ERRNO_MESSAGES`
- signals (`SIG*`), `POSIX_SIGNAL_NAMES`, `SA_*`, `SFD_*`
- files: `O_*`, `F_*`, `FD_CLOEXEC`, `LOCK_*`, `SEEK_*`, `AT_*`, `R_OK`, `W_OK`, `X_OK`, `F_OK`, `S_*`, `DT_*`
- wait and poll: `WNOHANG`, `WUNTRACED`, `WCONTINUED`, `POLL*`
- ioctl requests: `TIOC*`, `TCGETS`, `TCSETS`, `FIO*`
- mount and namespaces: `MS_*`, `MNT_*`, `UMOUNT_NOFOLLOW`, `CLONE_*`
- others: `POSIX_SPAWN_*`, `CLOCK_*`, `GRND_*`, `PR_*`, `RLIMIT_*`, `STDIN_FILENO`, `STDOUT_FILENO`, `STDERR_FILENO`
