# Host and environment

Names on this page come from `posix`.

## Ids and names

`posix_getpid()`, `posix_getppid()`, `posix_getuid()`, `posix_geteuid()`, `posix_getgid()`, `posix_getegid()`; `posix_gethostname()` returns `PosixStr`; `posix_uname()` returns `PosixUname` (`err`, `sysname`, `nodename`, `release`, `version`, `machine`).

## Clocks, sleep and random bytes

`posix_clock_ns(clock)` with `CLOCK_MONOTONIC`, `CLOCK_REALTIME` or `CLOCK_BOOTTIME`; `posix_now_ms()` (monotonic); `posix_sleep_ms(ms)` and `posix_sleep_ns(ns)` continue after a signal. `posix_getrandom(n)` returns `PosixBytes` from getrandom(2).

```tigr
from posix import posix_uname, posix_getuid, posix_now_ms, posix_sleep_ms, posix_getrandom, PosixUname, PosixBytes


def main() -> None:
    u: PosixUname = posix_uname()
    print(u.sysname, u.release, u.machine)
    print("uid", posix_getuid())
    start: int = posix_now_ms()
    posix_sleep_ms(20)
    print(posix_now_ms() - start >= 20)
    r: PosixBytes = posix_getrandom(8)
    print(len(r.data))


main()
```

## Environment

| Function | Does |
|---|---|
| `posix_getenv(name)` | `PosixStr`; `err` is `ENOENT` when unset (an empty value is a value) |
| `posix_setenv(name, value)`, `posix_unsetenv(name)` | change the process environment |
| `posix_environ()` | all `"NAME=value"` entries, in libc's order |
| `posix_environ_block()`, `posix_environ_address()` | the native `environ` array and the address of the variable |

These use libc's `environ`. Editing that memory directly is outside the contract.

```tigr
from posix import posix_getenv, posix_setenv, posix_unsetenv, posix_environ


def main() -> None:
    posix_setenv("TIGR_EXAMPLE", "1")
    print(posix_getenv("TIGR_EXAMPLE").value)
    posix_unsetenv("TIGR_EXAMPLE")
    print(posix_getenv("TIGR_EXAMPLE").err)    # 2 (ENOENT)
    print(len(posix_environ()) > 0)


main()
```

## Terminal and ioctl

`posix_ioctl(fd, request, arg)` passes an integer or the address of a block from `posix_alloc`; size the block for the request. `posix_get_winsize(fd)` returns `PosixWinsize` (`err`, `rows`, `cols`, `xpixel`, `ypixel`); `posix_set_winsize(fd, rows, cols, xpixel, ypixel)` sets it.

## Mount

`posix_mount(source, target, fstype, flags, data)` and `posix_umount(target, flags)`. An empty `source`, `fstype` or `data` passes NULL. Mounting needs privilege (`EPERM` otherwise); an unprivileged program can mount inside its own namespaces after `posix_unshare(CLONE_NEWUSER | CLONE_NEWNS)`.
