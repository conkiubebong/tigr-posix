# Testing

From a Windows host with WSL:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Daomai <path to daomai.exe> [-Distro Debian]
```

The script needs `gcc` in the WSL distribution. It runs:

1. `tests/layout_check.c` with `gcc -fsyntax-only`: every structure offset and size that the source hard-codes.
2. `tests/test_posix.tg`, built with `--target=linux-x64` and run in WSL: 360 checks. They cover the errno table against libc `strerror`; files, pipes, `flock`, `poll`; `stat` against coreutils `stat`; directory listings against `ls`; ids, `uname`, environment, clocks, random bytes; signals and `signalfd`; wait status decoding; both spawn paths; the process tree; `ioctl` window size on a pseudo-terminal; and mounting a tmpfs inside a user namespace.
