# tigr-posix documentation

- [Conventions](conventions.md): results and errors, bytes and text, native memory, constants.
- [Files, directories and pipes](files.md): descriptors, `stat`, paths, `poll`.
- [Processes](processes.md): spawn, fork and exec, wait, process tree.
- [Signals](signals.md): sending, masking, receiving with `signalfd`.
- [Host and environment](host.md): ids, names, clocks, random bytes, environment, ioctl, mount.
- [Design and origin](architecture.md): how the bindings are built, compiler gaps, sources.
- [Platforms, limits and troubleshooting](platforms.md)
- [Testing](testing.md)

## Platforms

| Platform | Status |
|---|---|
| Linux x86-64 | tested (WSL2 Debian 13, glibc 2.41) |
| Windows | not supported |
| Linux aarch64, musl, macOS, Android | not supported, not tested |

Build with `daomai build app.tg --target=linux-x64 -o app`. The result is a dynamically linked ELF that loads `libc.so.6`.

## Where the code is

The [module map](../MODULE_MAP.md) lists each file and its public names.
