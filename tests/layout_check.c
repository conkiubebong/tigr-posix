/* tests/layout_check.c - compile-time check of every structure offset and size that posix/__init__.tg and
   posix_proc.tg hard-code, against the system headers (x86-64 glibc). Build in WSL / on Linux:
   gcc -fsyntax-only tests/layout_check.c   (any error means a layout in the Tigr source is wrong) */
#define _GNU_SOURCE
#include <stddef.h>
#include <fcntl.h>
#include <dirent.h>
#include <signal.h>
#include <spawn.h>
#include <sys/stat.h>
#include <sys/statfs.h>
#include <sys/signalfd.h>
#include <sys/utsname.h>
#include <sys/ioctl.h>
#include <poll.h>

#define OFF(t, m, v) _Static_assert(offsetof(t, m) == (v), #t "." #m)
#define SIZE(t, v) _Static_assert(sizeof(t) == (v), "sizeof " #t)

SIZE(struct statx, 256);
OFF(struct statx, stx_mask, 0); OFF(struct statx, stx_blksize, 4); OFF(struct statx, stx_nlink, 16);
OFF(struct statx, stx_uid, 20); OFF(struct statx, stx_gid, 24); OFF(struct statx, stx_mode, 28);
OFF(struct statx, stx_ino, 32); OFF(struct statx, stx_size, 40); OFF(struct statx, stx_blocks, 48);
OFF(struct statx, stx_atime, 64); OFF(struct statx, stx_btime, 80); OFF(struct statx, stx_ctime, 96);
OFF(struct statx, stx_mtime, 112); OFF(struct statx, stx_rdev_major, 128); OFF(struct statx, stx_rdev_minor, 132);
OFF(struct statx, stx_dev_major, 136); OFF(struct statx, stx_dev_minor, 140);
OFF(struct statx_timestamp, tv_nsec, 8);
OFF(struct dirent, d_ino, 0); OFF(struct dirent, d_type, 18); OFF(struct dirent, d_name, 19);
SIZE(struct utsname, 390);
OFF(struct utsname, nodename, 65); OFF(struct utsname, release, 130); OFF(struct utsname, version, 195); OFF(struct utsname, machine, 260);
SIZE(struct statfs, 120);
OFF(struct statfs, f_type, 0); OFF(struct statfs, f_bsize, 8); OFF(struct statfs, f_blocks, 16);
OFF(struct statfs, f_bfree, 24); OFF(struct statfs, f_bavail, 32); OFF(struct statfs, f_files, 40); OFF(struct statfs, f_ffree, 48);
SIZE(struct winsize, 8);
OFF(struct winsize, ws_row, 0); OFF(struct winsize, ws_col, 2); OFF(struct winsize, ws_xpixel, 4); OFF(struct winsize, ws_ypixel, 6);
SIZE(struct sigaction, 152);
OFF(struct sigaction, sa_handler, 0);
SIZE(sigset_t, 128);
SIZE(struct signalfd_siginfo, 128);
OFF(struct signalfd_siginfo, ssi_signo, 0); OFF(struct signalfd_siginfo, ssi_code, 8); OFF(struct signalfd_siginfo, ssi_pid, 12);
OFF(struct signalfd_siginfo, ssi_uid, 16); OFF(struct signalfd_siginfo, ssi_status, 40);
SIZE(struct pollfd, 8);
OFF(struct pollfd, fd, 0); OFF(struct pollfd, events, 4); OFF(struct pollfd, revents, 6);
_Static_assert(sizeof(posix_spawn_file_actions_t) <= 80, "file actions block of posix_proc.tg");
_Static_assert(sizeof(posix_spawnattr_t) <= 336, "spawn attributes block of posix_proc.tg");
_Static_assert(sizeof(struct timespec) == 16, "timespec");
_Static_assert(SIGPIPE == 13, "the SIGPIPE bit of the default set in posix_proc.tg (byte 1, value 16)");

int main(void) { return 0; }