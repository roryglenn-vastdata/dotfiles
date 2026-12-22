#!/usr/bin/env bash
# Set up this machine's terminal: packages, Oh My Zsh and plugins, Ghostty
# config and shaders, and ~/.zshrc. Safe to run again: anything it replaces is
# moved to ~/.config/backups/dotfiles-<time>/ first, never deleted.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config/backups/dotfiles-$(date +%Y%m%d-%H%M%S)"
OLD_ZSHRC=""

# Move a file or folder aside, keeping its path under $BACKUP.
backup() {
  local target="$1"
  [[ -e "$target" || -L "$target" ]] || return 0
  local dest="$BACKUP${target#"$HOME"}"
  mkdir -p "$(dirname "$dest")"
  mv "$target" "$dest"
  echo "  moved $target -> $dest"
}

# Point $2 at $1, unless it already does.
link() {
  local src="$1" dest="$2"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "  ok $dest"
    return
  fi
  backup "$dest"
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "  linked $dest -> $src"
}

echo "1. Packages"
if [[ "$(uname)" == Darwin ]]; then
  if ! command -v brew >/dev/null; then
    echo "  Homebrew is missing. Install it from https://brew.sh, then run this again."
    exit 1
  fi
  brew bundle --file="$DOTFILES/Brewfile"
else
  echo "  Not macOS: install Ghostty, JetBrainsMono Nerd Font, eza, bat, lazygit,"
  echo "  fastfetch and fzf with your package manager."
fi

echo "2. Oh My Zsh and plugins"
if [[ -d "$HOME/.oh-my-zsh" ]]; then
  echo "  ok $HOME/.oh-my-zsh"
else
  # KEEP_ZSHRC: step 4 writes ~/.zshrc. RUNZSH/CHSH: don't start a shell or change it.
  # ZSH is set explicitly because the installer honors any $ZSH already exported.
  ZSH="$HOME/.oh-my-zsh" RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
plugin_dir="$HOME/.oh-my-zsh/custom/plugins"
for repo in Aloxaf/fzf-tab zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting; do
  dir="$plugin_dir/${repo#*/}"
  if [[ -d "$dir" ]]; then
    echo "  ok $dir"
  else
    git clone --quiet --depth 1 "https://github.com/$repo" "$dir"
    echo "  cloned $repo"
  fi
done

echo "3. Ghostty"
link "$DOTFILES/ghostty" "$HOME/.config/ghostty"
if [[ "$(uname)" == Darwin ]]; then
  # macOS loads this folder's config after ~/.config/ghostty and lets it win, so a
  # copy here would override the repo and run each shader twice.
  appsupport="$HOME/Library/Application Support/com.mitchellh.ghostty"
  backup "$appsupport/config.ghostty"
  backup "$appsupport/config"
fi

echo "4. zsh"
source_line="source \"$DOTFILES/zsh/zshrc\""
if [[ -f "$HOME/.zshrc" ]] && grep -qF "$source_line" "$HOME/.zshrc"; then
  echo "  ok $HOME/.zshrc"
else
  if [[ -e "$HOME/.zshrc" ]]; then
    backup "$HOME/.zshrc"
    OLD_ZSHRC="$BACKUP/.zshrc"
  fi
  cat > "$HOME/.zshrc" <<EOF
# Shared setup (Oh My Zsh, plugins, aliases) from the dotfiles repo.
$source_line

# Lines for this machine only go below. Installers that append to ~/.zshrc
# land here and stay out of the shared repo.
EOF
  echo "  wrote $HOME/.zshrc"
fi

echo "5. Check"
# Ghostty adds its CLI to PATH only in its own windows; on macOS it lives in the app.
ghostty_cli="$(command -v ghostty || echo /Applications/Ghostty.app/Contents/MacOS/ghostty)"
if [[ -x "$ghostty_cli" ]]; then
  # Capture the output: when stdout is a file (./install.sh > log), the validator
  # truncates it and wipes everything printed before.
  if problems="$("$ghostty_cli" +validate-config --config-file="$DOTFILES/ghostty/config.ghostty" 2>&1)"; then
    echo "  Ghostty config is valid"
  else
    echo "  Ghostty reported problems in the config:"
    echo "$problems"
  fi
else
  echo "  ghostty isn't on PATH yet; open Ghostty to check the config."
fi

echo
echo "Done. Open a new Ghostty window, or press cmd+shift+, to reload the config."
[[ "$(uname)" == Darwin ]] && echo "For the cmd+\` quick terminal, allow Ghostty in System Settings > Privacy & Security > Accessibility."
if [[ -n "$OLD_ZSHRC" ]]; then
  echo "Your previous ~/.zshrc is at $OLD_ZSHRC."
  echo "Copy any lines that belong to this machine only (PATH changes, exports) to the end of ~/.zshrc."
fi
