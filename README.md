# noir-scripts

Reusable shell and Python scripts shared by Noir projects.

Status: `0.1.0`, before 1.0. Scripts can still change between releases.

## Why

Every Noir project that wants a clipboard picker or a note search ends up with its own copy of the same scripts, and the copies drift: a fix lands in one project and never reaches the others. Copying files by hand also hides which version each project runs. noir-scripts is the single home for these helpers. Projects pin it as a git submodule instead of copying, and the launcher already does.

## Install

Requirements: a POSIX `sh`, plus the tools of the scripts you use (table below).

```sh
git clone https://github.com/noir-desktop/noir-scripts.git
cd noir-scripts
sh install.sh                  # installs into ~/.local/bin
```

Check the result:

```sh
ls ~/.local/bin | grep -E 'clip-clear|clip-pick|obsidian-note|translate'
```

`install.sh` options:

| Option | Effect |
|---|---|
| `--prefix DIR` | Install under `DIR` instead of `$HOME/.local` |
| `--uninstall` | Remove the installed files (a second run exits 0) |
| `-h` | Print the usage |

Every file of `bin/` goes into `<prefix>/bin`. Files that carry a `# @launcher.title` header (`clip-clear`, `translate`) also go into `<data>/noir-launcher/scripts`, where `<data>` is `$XDG_DATA_HOME` or `<prefix>/share`.

## Usage

| Script | What it does | Needs |
|---|---|---|
| `clip-pick` | Pick, delete or clear cliphist entries through `noir-launcher --dmenu` and copy the pick | `cliphist`, `wl-clipboard`, `noir-launcher` |
| `clip-clear` | Wipe cliphist history and clear the Wayland clipboard | `cliphist`, `wl-clipboard` |
| `obsidian-note` | Search an Obsidian vault or create a note in it | `noir-launcher`, `fd`, `python3`, `xdg-open` |
| `translate` | Print a translation to stdout | `curl`, `python3` |

```sh
clip-pick                              # choose an entry, it lands in the clipboard
obsidian-note search                   # or: obsidian-note create
translate "en:pt hello world"          # source:target, then the text
translate "hello world"                # auto-detect, translate to Portuguese
```

`obsidian-note` reads the vault from `$OBSIDIAN_VAULT` (default `~/Notes`).

### Launcher headers

A script appears in the launcher list when its header sits near the top:

```sh
#!/bin/sh
# @launcher.title Clear Clipboard
# @launcher.description Wipe cliphist history and clear the clipboard
# @launcher.category System
# @launcher.keywords ["clipboard", "clear", "wipe"]
```

The full header format is in the [noir-launcher README](https://github.com/noir-desktop/noir-launcher#scripts).

## Use as a submodule

```sh
git submodule add https://github.com/noir-desktop/noir-scripts.git vendor/noir-scripts
sh vendor/noir-scripts/install.sh --prefix DIR
```

A source tarball holds no submodule contents, so packaging must fetch this repository as a second source instead of reading `vendor/noir-scripts`.

## Development

Requirements: [`bats-core`](https://github.com/bats-core/bats-core) and `shellcheck`.

```sh
make test   # installer tests
make lint   # shellcheck bin/* and install.sh
```

## Security

- `translate` sends the text you type to `https://translate.googleapis.com/translate_a/single` over HTTPS and prints the result. Everything you type through it leaves the machine.
- `obsidian-note` hands `obsidian://` URLs to `xdg-open`, which opens or creates notes in the vault at `$OBSIDIAN_VAULT`.
- `clip-clear` runs `cliphist wipe` and `wl-copy --clear`. It destroys clipboard history by design.
- The installer writes only under the `--prefix` you give (and the scripts directory derived from it). Read a script before installing it, as with any dotfile.

## Contributing

Issues and pull requests are welcome. Run `make test lint` before you open one, and keep each script POSIX `sh` unless it needs bash.

## License

[MIT](LICENSE) © 2026 Fernando Moreira
