#!/usr/bin/env bash
#
# install.sh - Idempotent installer for this Vim configuration.
#
# Safe to run multiple times. It will:
#   1. Ensure the expected pack/ directory structure exists.
#   2. Symlink this repo to ~/.vim (if not already cloned there directly).
#   3. Symlink ~/.vimrc -> ~/.vim/vimrc, backing up any pre-existing file.
#   4. Init/update all git submodules (plugins & themes) without erroring
#      if they are already present and up to date.
#   5. Generate help tags for all plugins (:h nerdtree, :h fugitive, ...).
#
# Usage:
#   ./install.sh            # install / repair
#   ./install.sh --update   # also pull the latest version of every plugin
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TARGET_VIM_DIR="${HOME}/.vim"
TARGET_VIMRC="${HOME}/.vimrc"
BACKUP_SUFFIX="$(date +%Y%m%d%H%M%S).bak"

UPDATE=0
case "${1:-}" in
    "") ;;
    -u|--update) UPDATE=1 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) printf 'ERROR: unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac

log()  { printf '==> %s\n' "$1"; }
warn() { printf 'WARNING: %s\n' "$1" >&2; }
err()  { printf 'ERROR: %s\n' "$1" >&2; }

# ---------------------------------------------------------------------------
# Sanity checks
# ---------------------------------------------------------------------------
if ! command -v git >/dev/null 2>&1; then
    err "git is required but was not found in PATH."
    exit 1
fi

if ! command -v vim >/dev/null 2>&1; then
    warn "vim was not found in PATH. Configuration will still be installed."
fi

# Backs up $1 (a file, dir, or symlink) to a timestamped path if it exists
# and is not already the desired symlink target ($2, optional expected target).
backup_if_needed() {
    local path="$1"
    local expected_target="${2:-}"

    if [ -L "$path" ]; then
        local current_target
        current_target="$(readlink "$path")"
        if [ -n "$expected_target" ] && [ "$current_target" = "$expected_target" ]; then
            # Already correctly linked; nothing to do.
            return 1
        fi
        log "Removing outdated symlink: $path -> $current_target"
        rm -f "$path"
        return 0
    elif [ -e "$path" ]; then
        local backup="${path}.${BACKUP_SUFFIX}"
        log "Backing up existing $path to $backup"
        mv "$path" "$backup"
        return 0
    fi
    # Nothing exists at path.
    return 0
}

# ---------------------------------------------------------------------------
# 1. Ensure directory structure exists (idempotent even if submodules
#    haven't been checked out yet).
# ---------------------------------------------------------------------------
log "Ensuring pack/ directory structure exists"
mkdir -p "${SCRIPT_DIR}/pack/plugins/start"
mkdir -p "${SCRIPT_DIR}/pack/plugins/opt"
mkdir -p "${SCRIPT_DIR}/pack/themes/start"
mkdir -p "${SCRIPT_DIR}/pack/themes/opt"
mkdir -p "${SCRIPT_DIR}/undo"   # persistent undo files (see vimrc)

# ---------------------------------------------------------------------------
# 2. Symlink this repo to ~/.vim (skip if the script already lives there).
# ---------------------------------------------------------------------------
if [ "$SCRIPT_DIR" = "$TARGET_VIM_DIR" ]; then
    log "Repo already located at ${TARGET_VIM_DIR}; skipping ~/.vim symlink"
else
    if backup_if_needed "$TARGET_VIM_DIR" "$SCRIPT_DIR"; then
        log "Linking ${TARGET_VIM_DIR} -> ${SCRIPT_DIR}"
        ln -s "$SCRIPT_DIR" "$TARGET_VIM_DIR"
    else
        log "${TARGET_VIM_DIR} already correctly linked"
    fi
fi

# ---------------------------------------------------------------------------
# 3. Symlink ~/.vimrc -> ~/.vim/vimrc
# ---------------------------------------------------------------------------
VIMRC_TARGET="${TARGET_VIM_DIR}/vimrc"
if backup_if_needed "$TARGET_VIMRC" "$VIMRC_TARGET"; then
    log "Linking ${TARGET_VIMRC} -> ${VIMRC_TARGET}"
    ln -s "$VIMRC_TARGET" "$TARGET_VIMRC"
else
    log "${TARGET_VIMRC} already correctly linked"
fi

# ---------------------------------------------------------------------------
# 4. Init/update submodules (plugins & themes). Safe to re-run; git no-ops
#    if everything is already at the recorded commit.
# ---------------------------------------------------------------------------
log "Syncing and updating git submodules"
(
    cd "$SCRIPT_DIR"
    git submodule sync --recursive
    git submodule update --init --recursive
    if [ "$UPDATE" -eq 1 ]; then
        log "Updating plugins to their latest upstream versions"
        git submodule update --remote --merge
        log "Plugins updated; review with 'git diff --submodule' and commit the bumps"
    fi
)

# ---------------------------------------------------------------------------
# 5. Generate help tags so plugin docs are available through :help.
# ---------------------------------------------------------------------------
if command -v vim >/dev/null 2>&1; then
    log "Generating help tags"
    vim -Nu NONE -i NONE -es '+packloadall' '+helptags ALL' '+qa!' </dev/null || warn "helptags generation failed"
fi

if ! command -v fzf >/dev/null 2>&1; then
    warn "fzf binary not found; install it (e.g. 'apt install fzf') or run ${SCRIPT_DIR}/pack/plugins/start/fzf/install --bin"
fi
if ! command -v rg >/dev/null 2>&1; then
    warn "ripgrep (rg) not found; fzf.vim's :Rg (,g) needs it (e.g. 'apt install ripgrep')"
fi

log "Vim configuration installed successfully."
log "Run 'vim' and check ':scriptnames' or open a file to verify plugins load."
