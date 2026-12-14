# Platforms, limits and troubleshooting

## Platforms

Tested on Linux x86-64 (WSL2 Debian 13, glibc 2.41). Needs glibc 2.29 or newer: `statx` needs 2.28 and `posix_spawn_file_actions_addchdir_np` needs 2.29. `dlsym` comes from `libdl.so.2`. Older versions, other distributions, running as root and aarch64 have not been tested. The structure layouts are x86-64 only, and the library name `libc.so.6` rules out musl.

## Limits

- Single threaded, like every Tigr program. `setenv`, `unshare(CLONE_NEWUSER)` and `fork` rely on that.
- A signal handler cannot be a Tigr function.
- `posix_read` and `posix_write` move at most 1 MiB per call.
- Not wrapped: sockets (see `tigr-net`), `epoll`, `inotify`, `mmap`, `io_uring`, capabilities, `seccomp`, `setrlimit`, `chroot`, `sysinfo`.

## Troubleshooting

| Symptom | Cause |
|---|---|
| The program does not start on Windows | The imports declare `libc.so.6`; build with `--target=linux-x64` and run on Linux |
| The exit status is 0 after an error | A gap found with DaoMai 0.2.4; end with `posix_exit(code)` |
| `posix_spawn_process` returns `ENOENT` for a bare name | There is no `PATH` search; give a path, or use tigr-process |
| A script fails with `ENOEXEC` | It has no `#!` line; no shell is started for it |
| `posix_mount` returns `-EPERM` | Mounting needs privilege or your own namespaces |
