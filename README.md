# dotfiles

Personal CLI environment for Ubuntu servers. One command bootstraps:

- Shell: `zsh` + `zsh-autosuggestions` + `zsh-syntax-highlighting`
- Prompt: `starship`
- Multiplexer: `tmux`
- Modern coreutils: `eza`, `bat`, `fd-find`, `fzf`, `zoxide`, `btop`
- GPU monitoring: `nvtop`, `nvitop`
- Configs: `.zshrc`, `.zprofile`, `.tmux.conf`, `.gitconfig`, `.config/starship.toml`

## Install on a fresh server

```bash
git clone https://github.com/cadaverine/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
exec zsh
```

`install.sh` is idempotent. Re-run it whenever you pull updates.

## How it works

- `home/` mirrors the layout of `$HOME`. Files there are the source of truth.
- `install.sh` symlinks each file in `home/` into the matching `$HOME` path.
- Pre-existing files at the destination get moved to `~/.dotfiles-backup-<timestamp>/` before linking.

## Editing configs

Edit files inside `~/dotfiles/home/` (or edit the symlink target — same thing). Commit, push, and `git pull && ./install.sh` on every other server.

## Excluded by design

- SSH keys, tokens, `.env` — secrets do not belong in a public repo.
- `~/.zsh_history` — personal/noisy.
- Project-specific Python tools (`huggingface-hub`, etc.) — install per-project.
- CUDA/DGX/NVIDIA driver packages — hardware-specific, not portable.
