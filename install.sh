#!/usr/bin/env bash
# Bootstrap script: installs CLI utilities and links dotfiles into $HOME.
# Idempotent — safe to re-run. Existing dotfiles are backed up to ~/.dotfiles-backup-<timestamp>/.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_SRC="$REPO_DIR/home"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }

# ---------- 1. apt packages ----------
APT_PACKAGES=(
  zsh
  tmux
  git
  git-lfs
  curl
  ca-certificates
  eza
  bat
  fd-find
  fzf
  zoxide
  btop
  nvtop
  zsh-autosuggestions
  zsh-syntax-highlighting
  pipx
)

if command -v apt-get >/dev/null 2>&1; then
  log "Installing apt packages: ${APT_PACKAGES[*]}"
  sudo apt-get update -qq
  sudo apt-get install -y --no-install-recommends "${APT_PACKAGES[@]}"
else
  warn "apt-get not found — skipping package install. Install manually: ${APT_PACKAGES[*]}"
fi

# ---------- 2. starship (not in apt with current version) ----------
if ! command -v starship >/dev/null 2>&1; then
  log "Installing starship"
  curl -fsSL https://starship.rs/install.sh | sh -s -- --yes
else
  log "starship already installed: $(starship --version | head -1)"
fi

# ---------- 3. pipx tools ----------
if command -v pipx >/dev/null 2>&1; then
  pipx ensurepath >/dev/null 2>&1 || true
  for pkg in nvitop; do
    if ! pipx list --short 2>/dev/null | grep -q "^$pkg "; then
      log "pipx install $pkg"
      pipx install "$pkg"
    else
      log "$pkg already installed via pipx"
    fi
  done
else
  warn "pipx unavailable — skipping nvitop"
fi

# ---------- 4. symlink dotfiles ----------
log "Linking dotfiles from $HOME_SRC into \$HOME"
mkdir -p "$BACKUP_DIR"
moved_any=0

link_one() {
  local rel="$1"
  local src="$HOME_SRC/$rel"
  local dst="$HOME/$rel"
  [ -e "$src" ] || { warn "missing source: $src"; return; }
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    return  # already correct
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$dst" "$BACKUP_DIR/$rel"
    moved_any=1
  fi
  ln -s "$src" "$dst"
  log "  linked ~/$rel"
}

# enumerate everything inside home/, including hidden files, recursively
while IFS= read -r -d '' f; do
  rel="${f#$HOME_SRC/}"
  link_one "$rel"
done < <(find "$HOME_SRC" -type f -print0)

if [ "$moved_any" -eq 1 ]; then
  log "Existing files backed up to: $BACKUP_DIR"
else
  rmdir "$BACKUP_DIR" 2>/dev/null || true
fi

# ---------- 5. set zsh as default shell (optional) ----------
if [ -n "${SHELL:-}" ] && [ "$(basename "$SHELL")" != "zsh" ]; then
  if command -v zsh >/dev/null 2>&1; then
    log "Default shell is $SHELL — to switch, run: chsh -s $(command -v zsh)"
  fi
fi

log "Done. Open a new shell or run: exec zsh"
