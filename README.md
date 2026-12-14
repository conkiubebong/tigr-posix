# tigr-posix

Thin, safe Linux bindings for Tigr over libc: file descriptors, `stat`, directories, pipes, `poll`, starting programs (`posix_spawn` or `fork` + `execve`), `waitpid`, signals, `ioctl`, `mount`, ids, environment, clocks and `errno` messages. Linux x86-64 with glibc 2.29 or newer only.

## Install

```
daomai install tigr-posix
```

`update.json` does not list a published version yet. Until it does, build from a checkout with `--path`:

```
daomai build app.tg --target=linux-x64 --path <tigr-posix folder> -o app
```

## Quick start

```tigr
from posix import posix_open, posix_read_all, posix_close, posix_error_text, posix_utf8_text, PosixBytes
from posix_const import O_RDONLY, O_CLOEXEC


def main() -> None:
    fd: int = posix_open("/etc/hostname", O_RDONLY | O_CLOEXEC, 0)
    if fd < 0:
        print(posix_error_text(-fd))
        return
    data: PosixBytes = posix_read_all(fd, 4096)
    posix_close(fd)
    print(posix_utf8_text(data.data))


main()
```

A call that returns a number gives `-errno` when it fails; there are no exceptions.

## Imports

| Import | Gives | Page |
|---|---|---|
| `posix` | descriptors, files, stat, directories, pipes, ids, environment, clocks, ioctl, mount | [Files](posix/docs/files.md), [Host and environment](posix/docs/host.md) |
| `posix_proc` | start programs, wait, signals, process tree | [Processes](posix/docs/processes.md), [Signals](posix/docs/signals.md) |
| `posix_const` | constants generated from the system headers | [Conventions](posix/docs/conventions.md) |

Full index: [posix/docs/README.md](posix/docs/README.md). Licence: MIT or Apache-2.0.
