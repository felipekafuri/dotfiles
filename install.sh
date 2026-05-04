#!/usr/bin/env bash
# Idempotent dotfiles installer for a fresh macOS machine.
# Re-running is safe: each step checks if the work is already done.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf "\033[1;34m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

# 1. Xcode Command Line Tools
if ! xcode-select -p >/dev/null 2>&1; then
  log "Installing Xcode Command Line Tools (a GUI prompt will appear)…"
  xcode-select --install || true
  echo "Press <enter> after the Xcode CLT install completes."
  read -r _
else
  log "Xcode Command Line Tools already installed."
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  log "Installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# 3. Brewfile
log "Installing Homebrew packages from Brewfile (this can take a while)…"
brew bundle --file="$DOTFILES_DIR/Brewfile"

# 4. oh-my-zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  log "Installing oh-my-zsh…"
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  log "oh-my-zsh already installed."
fi

# 5. Symlink dotfiles into $HOME
backup_and_link() {
  local src="$1" dest="$2"
  if [[ -L "$dest" ]]; then
    rm "$dest"
  elif [[ -e "$dest" ]]; then
    log "Backing up existing $dest → ${dest}.backup-$(date +%s)"
    mv "$dest" "${dest}.backup-$(date +%s)"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  log "linked $dest → $src"
}

backup_and_link "$DOTFILES_DIR/zsh/.zshrc"        "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/tmux/.tmux.conf"   "$HOME/.tmux.conf"
backup_and_link "$DOTFILES_DIR/ghostty/config"    "$HOME/.config/ghostty/config"

# 6. tmux plugin manager + plugins
if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  log "Installing tmux plugin manager (tpm)…"
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
log "Installing tmux plugins via tpm…"
"$HOME/.tmux/plugins/tpm/bin/install_plugins" || warn "tpm install_plugins exited non-zero — run inside a tmux session if needed."

# 7. Claude Code (CLI) — install if missing
if ! command -v claude >/dev/null 2>&1; then
  log "Installing Claude Code CLI via npm…"
  if ! command -v npm >/dev/null 2>&1; then
    warn "npm not found. Install Node first (e.g. 'brew install node' or via nvm), then re-run."
  else
    npm install -g @anthropic-ai/claude-code
  fi
else
  log "Claude Code already installed: $(command -v claude)"
fi

# 8. Symlink Claude global config (settings.json + CLAUDE.md + commands)
mkdir -p "$HOME/.claude/commands"
backup_and_link "$DOTFILES_DIR/claude/settings.json" "$HOME/.claude/settings.json"
backup_and_link "$DOTFILES_DIR/claude/CLAUDE.md"     "$HOME/.claude/CLAUDE.md"
for cmd in "$DOTFILES_DIR"/claude/commands/*.md; do
  [[ -e "$cmd" ]] || continue
  backup_and_link "$cmd" "$HOME/.claude/commands/$(basename "$cmd")"
done

log "Done. Open a new terminal (or 'exec zsh') for changes to take effect."
log "Inside tmux, press prefix + I (capital i) the first time to install plugins if step 6 didn't auto-install."
log "Run 'claude' once to log in; plugins listed in settings.json will install on first launch."
