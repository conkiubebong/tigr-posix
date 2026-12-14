# Design and origin

## Design

- **Ints in, ints out.** When the module was written, the Linux back end of DaoMai 0.2.4 could not pass `list[u8]` or `str` to a C function, so every extern takes plain ints. Buffers are libc `calloc` blocks filled and read with `mem.read_*` and `mem.write_*`. No caller sees an address except through the functions listed in [Native memory](conventions.md#native-memory).
- **Generated constants.** `posix_const.tg` is printed by `tools/gen_const.c` from the system headers. Structure layouts used by the code are asserted by `tests/layout_check.c` against the headers.
- **`statx`, not `stat`.** One layout, 64-bit sizes, nanosecond times and birth time.
- **`posix_spawn` first, `fork` second.** `posix_spawn` shares memory with the child until `exec`, so a large heap is not copied. The FFI binds an unversioned symbol to the oldest glibc version, and `posix_spawn@GLIBC_2.2.5` runs a file with no `#!` through `/bin/sh`. A Tigr program must not start a shell behind your back, so `posix_spawn_process` reads the first bytes and sends every file that is not an ELF binary or a `#!` script (and any relative path combined with `cwd`) down the fork path, whose `execve` reports `ENOEXEC`. The fork path also handles `pdeathsig`. It works like Go's `forkExec`: set up with system calls only, report the child's errno through a close-on-exec pipe, reap the child on failure.
- **A clean child.** Empty signal mask and `SIGPIPE` at its default. A source descriptor numbered 0 to 2 is duplicated above 2 first, so the `dup2` calls cannot overwrite each other.
- **Signals as data.** Without handler functions, `signalfd` turns delivery into a readable descriptor that `poll` can wait on.
- **No hidden global state** apart from `environ` (libc's) and the dispositions you set.

## Compiler gaps (found with DaoMai 0.2.4, Linux target)

Reductions are in [`tests/gaps/`](../../tests/gaps) in the repository. Worked around here: `mem.alloc` crashes; a `list[u8]` argument of an extern crashes; a `str` argument of an extern does not compile; no tuples, floats, module `global` writes, virtual calls, `bytearray(n)`, `resize`, `mem.copy` or `mem.address_of`; `try/except` does not catch a trap; an uncaught error and `sys.exit(7)` leave the process status at 0 (use `posix_exit`); unversioned symbol binding picks the oldest glibc version. These notes describe version 0.2.4; later compilers have not been re-checked.

## Origin

- Rust [`libc`](https://github.com/rust-lang/libc) (MIT or Apache-2.0) and [`nix`](https://github.com/nix-rust/nix) (MIT): names of constants and structures, the shape of the safe wrappers. Read from the repositories in 2026-12.
- Go [`golang.org/x/sys/unix`](https://github.com/golang/sys) and [`syscall` / `os/exec`](https://github.com/golang/go) (BSD-3-Clause): constant tables, wait status macros, the `forkExec` sequence.
- The values themselves come from the system headers through a C compiler, not from either project.

No code is copied. The upstream licence texts are in [LICENSE-UPSTREAM](../LICENSE-UPSTREAM).
