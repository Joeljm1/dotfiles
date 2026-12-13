#!/usr/bin/env bash
set -euo pipefail

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR=""

MODE="symlink"
DRY_RUN=false
FORCE=false
TARGETS=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [CONFIG...]

Restore dotfiles from $DOTS_DIR into $CONFIG_DIR.

Options:
  -c, --copy       Copy directories instead of symlinking
  -n, --dry-run    Show what would be done without making changes
  -f, --force      Overwrite existing configs without backing them up
  -h, --help       Show this help message

Arguments:
  CONFIG           Specific config directory names to restore (default: all)
EOF
}

log() {
    printf '%s\n' "$*"
}

warn() {
    printf 'Warning: %s\n' "$*" >&2
}

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

run() {
    if $DRY_RUN; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -c|--copy)
            MODE="copy"
            shift
            ;;
        -n|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -f|--force)
            FORCE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            TARGETS+=("$@")
            break
            ;;
        -*)
            die "Unknown option: $1 (use --help for usage)"
            ;;
        *)
            TARGETS+=("$1")
            shift
            ;;
    esac
done

# Auto-discover top-level config directories if none were specified
if [[ ${#TARGETS[@]} -eq 0 ]]; then
    for entry in "$DOTS_DIR"/*/; do
        [[ -d "$entry" ]] || continue
        name="$(basename "$entry")"
        [[ "$name" == .* ]] && continue
        TARGETS+=("$name")
    done
fi

if [[ ${#TARGETS[@]} -eq 0 ]]; then
    die "No config directories found in $DOTS_DIR"
fi

ensure_backup_dir() {
    if [[ -z "$BACKUP_DIR" ]]; then
        BACKUP_DIR="$HOME/.dots-backup-$(date +%Y%m%d_%H%M%S)"
        run mkdir -p "$BACKUP_DIR"
    fi
}

run mkdir -p "$CONFIG_DIR"

for name in "${TARGETS[@]}"; do
    src="$DOTS_DIR/$name"
    dest="$CONFIG_DIR/$name"

    if [[ ! -d "$src" ]]; then
        warn "Skipping '$name': directory not found at $src"
        continue
    fi

    if [[ -z "$(ls -A "$src")" ]]; then
        warn "'$name' is empty (if it is a git submodule, run: git submodule update --init --recursive)"
    fi

    # Skip if already symlinked to the exact source
    if [[ "$MODE" == "symlink" && -L "$dest" ]]; then
        current_target="$(readlink -f "$dest" 2>/dev/null || true)"
        expected_target="$(readlink -f "$src")"
        if [[ "$current_target" == "$expected_target" ]]; then
            log "OK       $dest -> $src (already linked)"
            continue
        fi
    fi

    # Handle existing file, directory, or symlink at destination
    if [[ -e "$dest" || -L "$dest" ]]; then
        if $FORCE; then
            log "REMOVE   $dest"
            run rm -rf "$dest"
        else
            ensure_backup_dir
            log "BACKUP   $dest -> $BACKUP_DIR/$name"
            run mv "$dest" "$BACKUP_DIR/$name"
        fi
    fi

    if [[ "$MODE" == "symlink" ]]; then
        log "LINK     $dest -> $src"
        run ln -s "$src" "$dest"
    else
        log "COPY     $src -> $dest"
        run cp -a "$src" "$dest"
    fi
done

if [[ -n "$BACKUP_DIR" ]]; then
    log ""
    log "Existing configs backed up to: $BACKUP_DIR"
fi

log "Done."
