# dotfiles

My terminal setup: the Ghostty config and its two shaders, the shared part of
`~/.zshrc`, and the command-line tools they use. One script sets up a new
machine. Every tool here is free and open source.

| Path | What it is |
|---|---|
| `ghostty/config.ghostty` | Ghostty config: theme, font, glass, shaders, alerts, pane mode, quick terminal |
| `ghostty/shaders/starfield.glsl` | Drifting, twinkling stars and a faint nebula, drawn only on the dark background |
| `ghostty/shaders/comet-cursor.glsl` | A short comet trail when the cursor jumps a few cells |
| `zsh/zshrc` | Oh My Zsh, plugins, fzf-tab settings and the eza/bat/lazygit aliases |
| `Brewfile` | Ghostty, JetBrainsMono Nerd Font, eza, bat, lazygit, fastfetch, fzf |
| `install.sh` | Sets all of this up and can be run again safely |

## Set up a new Mac

```bash
# Homebrew first, if the machine doesn't have it: https://brew.sh
git clone https://github.com/roryglenn-vastdata/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

Then open a new Ghostty window, or press `cmd+shift+,` to reload. For the
`cmd+`` quick terminal, allow Ghostty in System Settings → Privacy & Security
→ Accessibility.

`install.sh` does five things and never deletes anything. Whatever it replaces
goes to `~/.config/backups/dotfiles-<time>/`, keeping its original path:

1. Installs the `Brewfile` with `brew bundle`. On Linux it lists the packages
   to install yourself.
2. Installs Oh My Zsh if it's missing, then clones `fzf-tab`,
   `zsh-autosuggestions` and `zsh-syntax-highlighting` into its custom
   plugins folder.
3. Links `~/.config/ghostty` to this repo's `ghostty/` folder. On macOS it
   also moves aside any config in
   `~/Library/Application Support/com.mitchellh.ghostty/` (see below).
4. Writes a new `~/.zshrc` that sources `zsh/zshrc`. If there was an old
   one, it says where the backup is so you can copy over lines that belong to
   that machine.
5. Checks the Ghostty config with `ghostty +validate-config`.

## Everyday use

The files are links into this repo, so editing Ghostty's config (`cmd+,`) or
`zsh/zshrc` changes the repo directly. Commit and push. On the other machines,
`git pull` and reload Ghostty (`cmd+shift+,`) or open a new shell. Run
`install.sh` again only after adding a tool, plugin or new linked file.

Anything that belongs to one machine only, such as a PATH entry or a work
login setting, goes in `~/.zshrc` below the `source` line, not in this repo.
Installers that append to `~/.zshrc` land there too, so they don't change
the shared file.

## Ghostty keys

- `cmd+ctrl+p` turns on pane mode. Then:
  - `h/j/k/l` or the arrow keys move between splits, and `shift+h/j/k/l`
    resizes them
  - `-` splits down and `\` splits right
  - `z` zooms, `=` evens out sizes and `x` closes a split
  - `esc` or `enter` leaves pane mode
- `cmd+`` opens the quick terminal from any app.
- `cmd+shift+,` reloads the config.

## Things to know

- **macOS loads two config files.** Ghostty reads
  `~/.config/ghostty/config.ghostty`, then the file in
  `~/Library/Application Support/com.mitchellh.ghostty/`, and the second one
  wins. If both exist, settings get overridden and shaders listed in both run
  twice, so `install.sh` moves the Application Support copy aside. If Ghostty
  ever creates that file again, move it aside or run `install.sh` again.
- **Ghostty 1.4.** Pane mode (key tables), long-command alerts and the comet
  shader's cursor uniforms need a recent Ghostty. `ghostty +validate-config`
  names any setting the installed version doesn't know.
- **The glass background needs macOS 26 or later.** On older macOS, change
  `background-blur = macos-glass-regular` to `background-blur = 20`.
- **Linux:** the macOS title bar and glass settings don't apply, and the quick
  terminal's global shortcut depends on the desktop. On Debian and Ubuntu,
  `bat` is installed as `batcat`, so the `cat` alias stays off until there's a
  `bat` command.
- **Claude Code's shell** sets `CLAUDECODE=1`. `zsh/zshrc` skips the aliases and
  banner there, so tools see plain `ls` and `cat` output.
- **Turning a shader off:** comment out its `custom-shader` line and reload.
- **`ghostty` on PATH:** Ghostty adds its CLI to PATH only in its own windows.
  Elsewhere on macOS, use `/Applications/Ghostty.app/Contents/MacOS/ghostty`.
  `install.sh` falls back to that path.
- **Don't redirect the validator to a file.** `ghostty +validate-config > log`
  truncates `log` and erases anything written to it earlier. `install.sh`
  captures its output to avoid this.
