# tigr_posix module map

Distribution `tigr_posix`. Imports: `posix`, `posix_proc`, `posix_const`. Dependencies: none (the compiler's built-in `mem` only; libc and libdl
through the FFI). Verified target: linux-x64 (glibc 2.29 or newer). Not usable on Windows.

| Capability | Public API | Source |
| --- | --- | --- |
| Constants generated from the system headers: errno and its 133 glibc messages, signals and their names, `O_*`, `S_*`, `DT_*`, `AT_*`, `F_*`, `LOCK_*`, `POLL*`, `W*`, `SIG*`, `SFD_*`, `MS_*`, `MNT_*`, ioctl requests, `CLONE_NEW*`, `POSIX_SPAWN_*`, `PR_*`, `RLIMIT_*` | `E*`, `POSIX_ERRNO_NAMES`, `POSIX_ERRNO_MESSAGES`, `SIG*`, `POSIX_SIGNAL_NAMES`, `O_*`... | `posix_const.tg` (from `tools/gen_const.c`) |
| Native memory and strings: libc calloc blocks, C strings, `char *[]`, UTF-8 | `posix_alloc`, `posix_free`, `posix_put`, `posix_get`, `posix_cstr`, `posix_str_at`, `posix_str_array`, `posix_utf8_bytes`, `posix_utf8_text`, `posix_has_nul` | `posix/__init__.tg` |
| errno with names and messages | `posix_errno`, `posix_set_errno`, `posix_errno_name`, `posix_strerror`, `posix_error_text`, `posix_libc_strerror` | `posix/__init__.tg` |
| File descriptors: open, read, write, seek, dup, pipe2, fcntl, flock, fsync, truncate, isatty, poll | `posix_open`, `posix_close`, `posix_read`, `posix_read_keep`, `posix_write`, `posix_write_all`, `posix_read_all`, `posix_lseek`, `posix_dup`, `posix_dup2`, `posix_dup3`, `posix_pipe2` (`PosixPipe`), `posix_fcntl`, `posix_set_nonblock`, `posix_set_cloexec`, `posix_is_open`, `posix_fsync`, `posix_fdatasync`, `posix_ftruncate`, `posix_flock`, `posix_isatty`, `posix_poll`, `posix_wait_fd`, `posix_bytes_available` | `posix/__init__.tg` |
| Paths and metadata | `posix_stat`, `posix_lstat`, `posix_fstat` (`PosixStat`), `posix_statfs` (`PosixStatfs`), `posix_read_dir` (`PosixDir`), `posix_mkdir`, `posix_rmdir`, `posix_unlink`, `posix_rename`, `posix_link`, `posix_symlink`, `posix_readlink`, `posix_realpath`, `posix_chmod`, `posix_fchmod`, `posix_chown`, `posix_truncate`, `posix_access`, `posix_exists`, `posix_getcwd`, `posix_chdir`, `posix_umask` | `posix/__init__.tg` |
| Host: ids, names, clocks, random, environment | `posix_getpid`, `posix_getppid`, `posix_getuid`, `posix_geteuid`, `posix_getgid`, `posix_getegid`, `posix_gethostname`, `posix_uname` (`PosixUname`), `posix_clock_ns`, `posix_now_ms`, `posix_sleep_ms`, `posix_sleep_ns`, `posix_getrandom`, `posix_getenv`, `posix_setenv`, `posix_unsetenv`, `posix_environ`, `posix_environ_block`, `posix_environ_address` | `posix/__init__.tg` |
| ioctl and mount | `posix_ioctl`, `posix_get_winsize`, `posix_set_winsize` (`PosixWinsize`), `posix_mount`, `posix_umount` | `posix/__init__.tg`, `posix_proc.tg` (`posix_unshare`) |
| Start programs | `PosixSpawn`, `PosixSpawned`, `posix_spawn_process`, `posix_spawn_fork`, `posix_fork`, `posix_execve`, `posix_execv`, `posix_exit`, `posix_exit_now` | `posix_proc.tg` |
| Wait | `posix_waitpid`, `PosixWait`, `posix_decode_wait_status`, `posix_wait_status_text` | `posix_proc.tg` |
| Signals | `posix_kill`, `posix_killpg`, `posix_raise`, `posix_sigmask`, `posix_sigblock`, `posix_sigunblock`, `posix_sigblocked`, `posix_sigpending`, `posix_signal_ignore`, `posix_signal_default`, `posix_signal_disposition`, `posix_signal_is_ignored`, `posix_signalfd`, `posix_signalfd_read` (`PosixSigInfo`), `posix_signal_name`, `posix_strsignal` | `posix_proc.tg` |
| Process groups, sessions, parent-death signal, namespaces | `posix_getpgid`, `posix_setpgid`, `posix_getsid`, `posix_setsid`, `posix_setuid`, `posix_setgid`, `posix_set_pdeathsig`, `posix_get_pdeathsig`, `posix_unshare` | `posix_proc.tg` |
| Process tree from /proc | `posix_proc_info` (`PosixProcInfo`), `posix_parse_proc_stat`, `posix_proc_pids`, `posix_proc_children`, `posix_proc_descendants`, `posix_kill_tree` | `posix_proc.tg` |

Tests (repository root): `tests/run_tests.ps1` (`tests/test_posix.tg` in WSL, `tests/layout_check.c` with gcc). Constant generator: `tools/gen_const.c`.
Compiler gap reductions: `tests/gaps/`.