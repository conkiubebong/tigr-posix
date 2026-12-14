# Signals

Names on this page come from `posix_proc`.

## Send

`posix_kill(pid, sig)`, `posix_killpg(pgid, sig)` (refuses `pgid <= 1`), `posix_raise(sig)`. Signal 0 only tests that the process exists.

## Block and inspect

`posix_sigmask(how, sigs)` with `SIG_BLOCK`, `SIG_UNBLOCK` or `SIG_SETMASK`; `posix_sigblock(sigs)`, `posix_sigunblock(sigs)`, `posix_sigblocked()`, `posix_sigpending()`.

## Ignore or restore

A Tigr program cannot give libc a function to call, so there are no handlers. The only dispositions are `posix_signal_ignore(sig)` and `posix_signal_default(sig)` (both through `posix_signal_disposition(sig, handler)`). `posix_signal_is_ignored(sig)` asks.

## Receive

Block the signal, then read it from a descriptor made with `posix_signalfd(sigs, flags)`. `posix_signalfd_read(fd)` returns `PosixSigInfo`: `err`, `signo`, `pid`, `uid`, `status`, `code`. The descriptor works with `posix_poll`.

```tigr
from posix import posix_wait_fd, posix_close
from posix_proc import posix_sigblock, posix_signalfd, posix_signalfd_read, posix_raise, posix_signal_name, PosixSigInfo
from posix_const import SIGUSR1, SFD_NONBLOCK, SFD_CLOEXEC, POLLIN


def main() -> None:
    posix_sigblock([SIGUSR1])
    fd: int = posix_signalfd([SIGUSR1], SFD_NONBLOCK | SFD_CLOEXEC)
    posix_raise(SIGUSR1)
    posix_wait_fd(fd, POLLIN, 1000)
    info: PosixSigInfo = posix_signalfd_read(fd)
    print(posix_signal_name(info.signo), info.pid)
    posix_close(fd)


main()
```

## Names

`posix_signal_name(sig)` gives `"SIGKILL"` (or `"SIG<n>"`); `posix_strsignal(sig)` gives glibc's text such as `"Killed"`.
