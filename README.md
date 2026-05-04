# dotfiles

My macOS dev environment, packaged for one-command setup on a new machine.

## What's in here

- **zsh** — `oh-my-zsh` + `zinit` + `starship` prompt. Plugins: `git`, `zsh-vi-mode`, `fast-syntax-highlighting`, `zsh-autosuggestions`, `zsh-completions`. Configures Go, Node (nvm), Python (pyenv/uv), Java (Zulu 17), Android SDK, Google Cloud SDK, gvm, Herd, pnpm, Windsurf.
- **tmux** — TPM-managed: `tmux-sensible`, `dracula/tmux`, `tmux-resurrect`, `tmux-continuum`. vi-mode copy, mouse on, auto-restore.
- **ghostty** — minimal config (font size, opacity).
- **claude/** — Claude Code global settings, `CLAUDE.md`, and custom slash commands. Includes plugin list + marketplaces (oh-my-claudecode, superpowers, pyright/gopls LSPs).
- **Brewfile** — every formula, cask, and VS Code extension from the source machine.
- **install.sh** — idempotent installer (backs up existing files before symlinking).

## Quick start (new Mac)

```bash
git clone https://github.com/<your-user>/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Then open a new terminal, run `claude` to log in, and you're done. See
[`CLAUDE.md`](./CLAUDE.md) for the full step-by-step (also readable by Claude
Code itself, so you can just say "follow CLAUDE.md and set up this machine"
after cloning).

## Layout

```
dotfiles/
├── Brewfile                # brew bundle dump from the source machine
├── install.sh              # idempotent installer
├── README.md               # this file
├── CLAUDE.md               # detailed install guide (also for Claude Code)
├── zsh/.zshrc              # zsh config, $HOME-relative
├── tmux/.tmux.conf         # tmux config
├── ghostty/config          # Ghostty terminal config
└── claude/
    ├── settings.json       # Claude Code global settings
    ├── CLAUDE.md           # global instructions for Claude (OMC orchestration)
    └── commands/           # custom /slash commands
        ├── brainstorming.md
        ├── extract-theme.md
        └── frontend-design.md
```

## Re-running the installer

`install.sh` is safe to re-run — it backs up any existing target file to
`<path>.backup-<timestamp>` before replacing it with a symlink, and skips brew
packages that are already installed.

## Updating

After changing a dotfile, the symlinks mean it's already live — just
`source ~/.zshrc` or reload tmux (`prefix + r` if you've added the binding,
otherwise `tmux source ~/.tmux.conf`). Then `git commit && git push`.

To refresh the Brewfile on the source machine:

```bash
brew bundle dump --file=~/dotfiles/Brewfile --force
```
