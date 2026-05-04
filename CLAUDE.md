# Dotfiles — instructions for Claude Code

You are Claude Code running in a freshly-cloned copy of this repo on a new macOS
machine. The user wants you to bring this machine up to the same configuration
as their previous machine. Read this file end-to-end before doing anything.

## What this repo contains

| Path | Purpose |
|------|---------|
| `Brewfile` | Every Homebrew formula, cask, and VS Code extension the user had on the source machine. Includes `tmux`, `starship`, `gh`, `neovim`, `fzf`, `ripgrep`, Go toolchain, Python, Java (zulu@17), Ghostty (cask), aerospace, orbstack, and the user's full VS Code extension list. |
| `zsh/.zshrc` | The user's templated zsh config. Uses oh-my-zsh + zinit. Theme = starship (with spaceship as fallback). Hardcoded `/Users/<username>/` paths from the source machine have been replaced with `$HOME` so it works on any account. |
| `tmux/.tmux.conf` | tmux config with TPM, dracula theme, vi-mode copy, resurrect + continuum (auto-restore on launch). |
| `ghostty/config` | Ghostty terminal config (font-size 15, opacity tweaks). |
| `claude/settings.json` | Claude Code global settings: enables agent teams, vim editor mode, OMC HUD statusline, and the user's plugin list (pyright-lsp, gopls-lsp, superpowers, oh-my-claude, oh-my-claudecode) plus the marketplaces those plugins come from. |
| `claude/CLAUDE.md` | The user's global Claude instructions (oh-my-claudecode orchestration rules). Symlinked to `~/.claude/CLAUDE.md`. |
| `claude/commands/` | Custom slash commands: `brainstorming`, `extract-theme`, `frontend-design`. |
| `install.sh` | Idempotent installer that does all the work below. |

## How to install (preferred path)

Run the installer:

```bash
cd ~/dotfiles    # or wherever this repo was cloned
chmod +x install.sh
./install.sh
```

`install.sh` is idempotent — re-running is safe. It backs up any existing dotfile
to `<file>.backup-<timestamp>` before symlinking.

## What `install.sh` does (in order)

1. **Xcode Command Line Tools** — required for Homebrew. GUI prompt appears once.
2. **Homebrew** — installs to `/opt/homebrew` on Apple Silicon, `/usr/local` on Intel.
3. **`brew bundle`** — installs every entry from `Brewfile`. This is the slow step (15–30 min).
4. **oh-my-zsh** — installed with `KEEP_ZSHRC=yes` so it does not overwrite our `.zshrc`.
5. **Symlinks** — `~/.zshrc`, `~/.tmux.conf`, `~/.config/ghostty/config` are linked to this repo.
6. **tmux plugin manager (tpm)** — cloned to `~/.tmux/plugins/tpm`, then `install_plugins` runs the plugins listed in `.tmux.conf` (sensible, dracula, resurrect, continuum).
7. **Claude Code CLI** — installed via `npm i -g @anthropic-ai/claude-code` if missing. Requires Node; install with `brew install node` first if `npm` is not present.
8. **Claude config symlinks** — `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, and every file in `~/.claude/commands/` are linked to this repo.

## Things that need a human after `install.sh` finishes

- **Open a new terminal** (or run `exec zsh`) so the new shell config takes effect.
- **First `claude` launch** — log in to Anthropic. Once logged in, the plugins listed in `settings.json` (`enabledPlugins`) auto-install on first run because their marketplaces (`extraKnownMarketplaces`) are also declared.
- **Run `omc setup`** if the user wants the full oh-my-claudecode experience (the `claude/CLAUDE.md` references its agents and skills).
- **Inside tmux**, press `prefix + I` (capital i) the first time you start a session if step 6 did not auto-install plugins.
- **GUI app permissions** — Ghostty, aerospace, orbstack, etc. may need Accessibility / Full Disk Access permissions granted in System Settings.
- **SSH / GitHub auth** — copy SSH keys over manually OR run `gh auth login`. Not handled by this repo.
- **NVM, pyenv, gvm, SDKMAN** — installed by Brewfile/zshrc but Node/Python/Go versions still need installing (`nvm install --lts`, `pyenv install 3.12`, etc.).
- **Java home** — `.zshrc` points at `zulu-17.jdk`. The Brewfile installs `cask "zulu@17"`, so this resolves automatically. If a different JDK version is wanted, edit `zsh/.zshrc:JAVA_HOME`.

## Verification checklist (run before claiming done)

```bash
# Each line should print a path or version, not 'not found':
command -v brew && brew --version
command -v zsh && zsh --version
command -v tmux && tmux -V
command -v starship && starship --version
command -v claude && claude --version
test -L ~/.zshrc && echo "zshrc linked" || echo "zshrc NOT linked"
test -L ~/.tmux.conf && echo "tmux linked" || echo "tmux NOT linked"
test -L ~/.config/ghostty/config && echo "ghostty linked" || echo "ghostty NOT linked"
test -L ~/.claude/settings.json && echo "claude settings linked" || echo "claude settings NOT linked"
```

## Notes on the original machine's environment (for context)

- Homebrew prefix: `/opt/homebrew` (Apple Silicon).
- Shell: zsh via Homebrew.
- Prompt: starship (active) with spaceship configured as a fallback.
- Editor mode in Claude: vim.
- Personal aliases in `.zshrc`: `axioms` and `clients` attach to specific tmux sessions used by the previous owner of these dotfiles — harmless if those tmux sessions don't exist.
- Some entries in `Brewfile` are scoped to user-owned taps (`felipekafuri/local`, `matheuskafuri/devnews`). If those taps are private or unavailable on the new machine's GitHub account, comment them out and re-run `brew bundle`.
