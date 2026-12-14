# Noir Scripts

Every Noir project ships its own copies of the same helper scripts, and the copies drift: a fix lands in one project and never reaches the others. Noir Scripts is the single home for the reusable helpers. The launcher consumes this repository as a submodule; other Noir projects can do the same instead of copying files by hand.

Status: `0.1.0`, before 1.0. Scripts can still change between releases.

## Scripts

| Script | What it does | Needs |
|---|---|---|
| `bin/clip-clear` | Wipe cliphist history and clear the Wayland clipboard | `cliphist`, `wl-clipboard` (`wl-copy`) |
| `bin/clip-pick` | Pick, delete, or clear cliphist entries through `noir-launcher --dmenu` | `cliphist`, `wl-clipboard`, `noir-launcher` |
| `bin/obsidian-note` | Search an Obsidian vault or create a note in it, through `noir-launcher --dmenu` | `noir-launcher`, `fd`, `python3`, `xdg-open` (vault at `$OBSIDIAN_VAULT`, default `~/Notes`) |
| `bin/translate` | Translate a phrase, printed to stdout (used as an inline `# @launcher.output` script) | `curl`, `python3` |

Scripts that carry `# @launcher.title` headers (`clip-clear`, `translate`) are listed by the launcher. A header sits near the top of the script:

```sh
#!/bin/sh
# @launcher.title Clear Clipboard
# @launcher.description Wipe cliphist history and clear the clipboard
# @launcher.category System
# @launcher.keywords ["clipboard", "clear", "wipe"]
```

Only files with a `# @launcher.title ` line are also installed into the launcher scripts directory; every file of `bin/` goes into `<prefix>/bin`. The full header format is documented in the [launcher README](https://github.com/noir-desktop/noir-launcher#scripts).

## Install

```sh
sh install.sh --prefix DIR   # install into DIR/bin and DIR/share/noir-launcher/scripts
sh install.sh --prefix DIR --uninstall
```

Without `--prefix`, the installer uses `$HOME/.local`. `XDG_DATA_HOME` is respected for the scripts directory, defaulting to `<prefix>/share`. Pass `--uninstall` to remove the installed files; running it twice exits 0.

## Use as a submodule

Consumers pin this repository instead of copying scripts by hand:

```sh
git submodule add https://github.com/noir-desktop/noir-scripts.git vendor/noir-scripts
```

Then run `sh vendor/noir-scripts/install.sh --prefix DIR` from the consumer's own installer. A tarball with no submodule contents holds no scripts, so packaging must fetch this repository as a second source rather than reading the submodule directory.

## Security

- `translate` sends the typed text to a Google Translate endpoint (`https://translate.googleapis.com/translate_a/single`) over HTTPS and prints the result to stdout. Everything you type through it leaves the machine.
- `obsidian-note` writes into the vault at `$OBSIDIAN_VAULT` (default `~/Notes`) by opening `obsidian://` URLs.
- `clip-clear` wipes the clipboard history (`cliphist wipe`) and clears the Wayland clipboard. It destroys data by design.
- The scripts run locally and install only under the given `--prefix`. Read them before installing, as with any dotfile.

## License

[MIT](LICENSE) © 2026 Fernando Moreira
