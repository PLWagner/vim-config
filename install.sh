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
#
# Usage:
#   ./install.sh
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
TARGET_VIM_DIR="${HOME}/.vim"
TARGET_VIMRC="${HOME}/.vimrc"
BACKUP_SUFFIX="$(date +%Y%m%d%H%M%S).bak"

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
)

log "Vim configuration installed successfully."
log "Run 'vim' and check ':scriptnames' or open a file to verify plugins load."
