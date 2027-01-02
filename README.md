# Lopix Libraries 0.2.1

Build native X11 applications in FicshScript on x86-64 Linux. Lopix ships
as source modules. Import the application kit for a complete window, or
use individual modules for drawing, text, input and desktop services.

## Install

On Arch Linux, CachyOS, Debian 13, Ubuntu 24.04 and 26.04,
Fedora 44 and 45, and OpenMandriva Rock and ROME:

```sh
curl -fsSL https://lopix.org/install.sh | sh -s -- libs
```

The library is then in `/usr/share/lopix-libs`. The
[application guide](docs/guide.md#use-the-installed-package) shows how to build with it.

## Render the gallery

Use GNU Make, FicshScript 26.3.4.2 with its matching standard library, and
Bubblewrap. Set `FICSH_ROOT` to the directory containing `std`. The Makefile
looks for `build/ficshc` there, then tries `ficshc` on your path. You can
also set `FICSHC` to the full executable path.

Install Cairo, Pango, GLib and a sans and monospace font such as DejaVu.
See the [manifest](manifest.toml) for library names by module.

```sh
make gallery
```

Open `build/fast/gallery.png` to see the controls. Compare it with
`build/fast/gallery-contrast.png` to check high contrast. The gallery
runs offscreen, so it works without a desktop session.

## Build an application

The [application guide](docs/guide.md) walks through building a small list
editor, testing a field and using the libraries in your own project.

| Start here | What you'll find |
| --- | --- |
| [Starter project](examples/starter/) | A working app with persistent settings, keyboard shortcuts and Undo |
| [Note](examples/note.fsc) | A single window with editable state and a placeholder for saving |
| [Player](examples/player.fsc) | Pictures in shared memory, a small window above all others, and a pointer that is held |
| [Gallery](examples/scene.fsc) | Drawing controls onto a Cairo canvas |
| [Application kit](src/lopix/app/kit.fsc) | Window, control and action APIs |

## Check a change

```sh
make test
make -f quick.mk quick
```

`make test` builds the gallery and checks values and widget state.
For an X11 smoke test, point `SERVER` at a built Lopix Server executable
and run `make smoke`. The runner starts a separate display. See
[Contributing](CONTRIBUTING.md) for change and test guidelines.

## License

Copyright © 2026 Gavin X. The [MIT License](LICENSE) covers the original
code, documentation and reusable artwork. The symbolic icons and file
artwork derive from Lopix designs. See [NOTICE](NOTICE) for permissions
covering official logos and wordmarks.
