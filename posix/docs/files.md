# Files, directories and pipes

All names on this page come from `posix`. See [Conventions](conventions.md) for results and errors.

## Descriptors

| Function | Does |
|---|---|
| `posix_open(path, flags, mode)` | open(2). Flags are used as given; add `O_CLOEXEC` unless children must inherit the descriptor |
| `posix_close(fd)` | close(2) |
| `posix_read(fd, out, max)` | append up to `max` bytes to `out`; returns the count, 0 at end of file |
| `posix_read_keep(fd, out, max, keep)` | read, but append only the first `keep` bytes (bounded capture) |
| `posix_read_all(fd, limit)` | read to end of file or `limit` bytes; returns `PosixBytes` (`data`, `err`, `truncated`) |
| `posix_write(fd, data, off, n)` | one write(2); may take fewer than `n` bytes |
| `posix_write_all(fd, data)` | write everything, waiting when a non-blocking descriptor is full |
| `posix_lseek(fd, off, whence)` | lseek(2) |
| `posix_dup(fd)`, `posix_dup2(old, new)`, `posix_dup3(old, new, flags)` | duplicate |
| `posix_fcntl(fd, cmd, arg)` | fcntl(2) with an integer argument |
| `posix_set_nonblock(fd, on)`, `posix_set_cloexec(fd, on)` | change flags |
| `posix_is_open(fd)` | True if the descriptor is open |
| `posix_fsync(fd)`, `posix_fdatasync(fd)`, `posix_ftruncate(fd, length)` | flush and resize |
| `posix_flock(fd, op)` | flock(2) with `LOCK_SH`, `LOCK_EX`, `LOCK_UN`, optionally `LOCK_NB` |
| `posix_isatty(fd)` | True for a terminal |

`posix_read`, `posix_read_keep` and `posix_write` move at most 1 MiB per call.

```tigr
from posix import posix_open, posix_write_all, posix_lseek, posix_read, posix_close, posix_unlink, posix_utf8_bytes, posix_utf8_text, posix_error_text
from posix_const import O_RDWR, O_CREAT, O_TRUNC, O_CLOEXEC, SEEK_SET


def main() -> None:
    path: str = "/tmp/tigr_posix-example.txt"
    fd: int = posix_open(path, O_RDWR | O_CREAT | O_TRUNC | O_CLOEXEC, 420)    # mode 0644
    if fd < 0:
        print(posix_error_text(-fd))
        return
    posix_write_all(fd, posix_utf8_bytes("hello"))
    posix_lseek(fd, 0, SEEK_SET)
    data: list[int] = []
    posix_read(fd, data, 100)
    posix_close(fd)
    posix_unlink(path)
    print(posix_utf8_text(data))


main()
```

## Metadata

`posix_stat` follows a final symbolic link, `posix_lstat` describes the link, `posix_fstat` takes a descriptor. All three use `statx` and return `PosixStat`:

- fields: `err`, `dev`, `ino`, `mode`, `nlink`, `uid`, `gid`, `rdev`, `size`, `blksize`, `blocks`, `atime_s`, `atime_ns`, `mtime_s`, `mtime_ns`, `ctime_s`, `ctime_ns`, `birth_s`, `birth_ns`, `has_birth`
- methods: `file_type()`, `is_dir()`, `is_file()`, `is_symlink()`, `is_char_device()`, `is_block_device()`, `is_fifo()`, `is_socket()`, `perm()`

`birth_s` is 0 and `has_birth` False when the file system keeps no creation time.

`posix_statfs(path)` returns `PosixStatfs`: `err`, `fs_type`, `bsize`, `blocks`, `bfree`, `bavail`, `files`, `ffree`.

## Paths and directories

| Function | Note |
|---|---|
| `posix_mkdir(path, mode)`, `posix_rmdir(path)`, `posix_unlink(path)` | |
| `posix_rename(old, new)`, `posix_link(existing, newpath)`, `posix_symlink(target, linkpath)` | |
| `posix_readlink(path)`, `posix_realpath(path)` | return `PosixStr` (`value`, `err`) |
| `posix_chmod(path, mode)`, `posix_fchmod(fd, mode)`, `posix_chown(path, uid, gid)` | -1 leaves an owner field unchanged |
| `posix_truncate(path, length)` | |
| `posix_access(path, mode)`, `posix_exists(path)` | a dangling symbolic link counts as missing |
| `posix_getcwd()`, `posix_chdir(path)` | `posix_getcwd` returns `PosixStr` |
| `posix_umask(mask)` | sets the mask and returns the previous one |

`posix_read_dir(path, sort_names)` returns `PosixDir` with `names`, `kinds` (`DT_*`, possibly `DT_UNKNOWN`) and `inos`, without `.` and `..`. With `sort_names` True the entries are in byte order, as Go's `os.ReadDir`.

```tigr
from posix import posix_read_dir, posix_stat, posix_error_text, PosixDir, PosixStat


def main() -> None:
    d: PosixDir = posix_read_dir("/etc", True)
    if d.err != 0:
        print(posix_error_text(d.err))
        return
    for name in d.names:
        st: PosixStat = posix_stat("/etc/" + name)
        if st.err == 0 and st.is_file():
            print(name, st.size)


main()
```

## Pipes and poll

`posix_pipe2(flags)` returns `PosixPipe` (`read_fd`, `write_fd`, `err`). `posix_poll(fds, events, revents, timeout_ms)` returns the number of ready descriptors (0 on timeout); `revents` must already have one entry per descriptor. `posix_wait_fd(fd, events, timeout_ms)` waits on one descriptor and returns the ready bits. A negative timeout waits for ever. `posix_bytes_available(fd)` reports the bytes waiting (`FIONREAD`).

```tigr
from posix import posix_pipe2, posix_write_all, posix_wait_fd, posix_bytes_available, posix_close, posix_utf8_bytes, PosixPipe
from posix_const import O_CLOEXEC, POLLIN


def main() -> None:
    p: PosixPipe = posix_pipe2(O_CLOEXEC)
    posix_write_all(p.write_fd, posix_utf8_bytes("data"))
    ready: int = posix_wait_fd(p.read_fd, POLLIN, 1000)
    print(ready & POLLIN, posix_bytes_available(p.read_fd))
    posix_close(p.read_fd)
    posix_close(p.write_fd)


main()
```
