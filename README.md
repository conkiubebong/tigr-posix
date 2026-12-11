# tigr-posix

Thin, safe Linux bindings through libc FFI for Tigr: errno messages, file descriptors, stat, directories, pipes, fork/exec and posix_spawn, waitpid, signals, ioctl, mount, umask and process IDs. Linux x64 only (glibc >= 2.29).

## Install

```
daomai install tigr-posix
```

## Quick start

```tigr
import posix
from posix_const import O_RDONLY, O_WRONLY, O_CREAT, O_CLOEXEC

# Open and read a file
fd = posix.posix_open("/etc/hostname", O_RDONLY | O_CLOEXEC, 0)
if fd < 0:
    print(posix.posix_error_text(-fd))
    exit(1)
data: list[int] = []
posix.posix_read(fd, data, 256)
posix.posix_close(fd)
print(posix.posix_utf8_text(data))

# Stat a path
st = posix.posix_stat("/etc/hostname")
if st.err == 0:
    print("size:", st.size, "mode:", st.mode)

# Read a directory
d = posix.posix_read_dir("/tmp", True)
for name in d.names:
    print(name)

# Get process IDs
print(posix.posix_getpid(), posix.posix_getuid())
```

## API

### `posix_open(path: str, flags: int, mode: int) -> int`
open(2). Returns the file descriptor or `-errno`.

### `posix_close(fd: int) -> int`
close(2). Returns 0 or `-errno`.

### `posix_read(fd: int, out: list[int], max: int) -> int`
Read at most `max` bytes and append them to `out`. Returns the byte count (0 = EOF) or `-errno`.

### `posix_write(fd: int, data: list[int], off: int, n: int) -> int`
One write(2) of `data[off:off+n]`. Returns bytes taken or `-errno`.

### `posix_write_all(fd: int, data: list[int]) -> int`
Write every byte, waiting when non-blocking. Returns 0 or `-errno`.

### `posix_read_all(fd: int, limit: int) -> PosixBytes`
Read until EOF or `limit` bytes. `result.truncated` is True when the limit was hit.

### `posix_lseek(fd: int, off: int, whence: int) -> int`
lseek(2). Returns new position or `-errno`.

### `posix_stat(path: str) -> PosixStat`
stat(2), following symbolic links.

### `posix_lstat(path: str) -> PosixStat`
lstat(2), describing the symlink itself.

### `posix_fstat(fd: int) -> PosixStat`
fstat(2) through statx.

### `posix_read_dir(path: str, sort_names: bool) -> PosixDir`
Read directory entries, excluding `.` and `..`. With `sort_names=True` entries come in byte order.

### `posix_pipe2(flags: int) -> PosixPipe`
pipe2(2). Pass `O_CLOEXEC` as needed. Returns `PosixPipe` with `read_fd` and `write_fd`.

### `posix_set_nonblock(fd: int, on: bool) -> int`
Set or clear O_NONBLOCK on a file descriptor.

### `posix_poll(fds: list[int], events: list[int], revents: list[int], timeout_ms: int) -> int`
poll(2) over multiple descriptors. Returns the ready count, 0 on timeout, or `-errno`.

### `posix_wait_fd(fd: int, events: int, timeout_ms: int) -> int`
Wait on a single descriptor. Returns the ready event bits, 0 on timeout, or `-errno`.

### `posix_getpid() -> int`
Current process ID.

### `posix_getuid() -> int`
Real user ID.

### `posix_getgid() -> int`
Real group ID.

### `posix_geteuid() -> int`
Effective user ID.

### `posix_getegid() -> int`
Effective group ID.

### `posix_getcwd() -> PosixStr`
Current working directory.

### `posix_getenv(name: str) -> PosixStr`
Environment variable value. `err` is ENOENT when not set.

### `posix_setenv(name: str, value: str) -> int`
setenv(3) with overwrite. Returns 0 or `-errno`.

### `posix_clock_ns(clock: int) -> int`
clock_gettime in nanoseconds (CLOCK_MONOTONIC, CLOCK_REALTIME).

### `posix_now_ms() -> int`
Monotonic milliseconds.

### `posix_sleep_ms(ms: int) -> int`
Sleep for ms milliseconds (retries on EINTR). Returns 0 or `-errno`.

### `posix_error_text(e: int) -> str`
Rust-style error message: `"No such file or directory (os error 2)"`.

### `posix_errno() -> int`
The errno of the last failed libc call.

### `posix_alloc(n: int) -> int`
A zeroed native block of n bytes (libc calloc). Must be freed with `posix_free`.

### `posix_free(p: int) -> None`
Free a native block allocated with `posix_alloc`.

### `PosixStat`
File metadata from statx. Fields: `err`, `size`, `mode`, `uid`, `gid`, `mtime_s`, `mtime_ns`, etc. Methods: `is_file()`, `is_dir()`, `is_symlink()`, `perm()`.

### `PosixBytes`
Bytes plus an error code. Fields: `data: list[int]`, `err: int`, `truncated: bool`.

### `PosixStr`
String result. Fields: `value: str`, `err: int`.

### `PosixDir`
Directory listing. Fields: `names: list[str]`, `kinds: list[int]`, `inos: list[int]`, `err: int`.

### `PosixPipe`
A pipe pair. Fields: `read_fd: int`, `write_fd: int`, `err: int`.

## Platform support

| Platform | Status |
|----------|--------|
| Windows x64 | ❌ |
| Linux x64 | ✅ |
| Android ARM64 | ❌ |

## License
MIT or Apache-2.0 — see LICENSE files.
