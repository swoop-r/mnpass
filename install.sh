#!/usr/bin/env bash
set -euo pipefail

# install.sh - Install mnpass into /usr/local/bin, create /usr/local/share/wordlists,
# optionally copy user-provided wordlists, and install the mnpass man page.
#
# Usage:
#   ./install.sh                 # install mnpass & manpage, create wordlist dir (no wordlists copied)
#   ./install.sh --user-wordlists ./wordlists
#   ./install.sh --dry-run
#   ./install.sh --help

PROGNAME="$(basename "$0")"
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
MNPASS_SRC="$PROJECT_DIR/mnpass"
MAN_SRC="$PROJECT_DIR/mnpass.1"
DEFAULT_WORDLIST_DIR="/usr/local/share/wordlists"
INSTALL_BIN="/usr/local/bin/mnpass"
DRY_RUN=0
USER_WORDLISTS=""

usage() {
  cat <<EOF
$PROGNAME - install mnpass and support files system-wide

Options:
  --user-wordlists <path>   Copy user's wordlists from <path> into $DEFAULT_WORDLIST_DIR
  --dry-run                 Print actions but don't perform writes
  --help                    Show this message
EOF
  exit 1
}

# simple sudo wrapper: run command with sudo if not root and sudo is available
_run_as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    if command -v sudo >/dev/null 2>&1; then
      sudo "$@"
    else
      echo "Error: this operation requires root privileges but sudo is not available." >&2
      exit 2
    fi
  fi
}

# parse args
while [ $# -gt 0 ]; do
  case "$1" in
    --help) usage ;;
    --dry-run) DRY_RUN=1; shift ;;
    --user-wordlists) shift; USER_WORDLISTS="${1:-}"; shift ;;
    *) echo "Unknown arg: $1"; usage ;;
  esac
done

echo "Project dir: $PROJECT_DIR"
echo "mnpass source: $MNPASS_SRC"
echo "man source: $MAN_SRC"
echo "Target binary: $INSTALL_BIN"
echo "Target wordlist dir: $DEFAULT_WORDLIST_DIR"
if [ -n "$USER_WORDLISTS" ]; then
  echo "User wordlists path: $USER_WORDLISTS"
fi
if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN mode - no changes will be made."
fi
echo ""

# checks
if [ ! -f "$MNPASS_SRC" ]; then
  echo "Error: mnpass script not found at $MNPASS_SRC" >&2
  exit 3
fi

# Install mnpass
install_mnpass() {
  echo "Installing mnpass -> $INSTALL_BIN"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY: mkdir -p /usr/local/bin"
    echo "DRY: copy $MNPASS_SRC -> $INSTALL_BIN"
    echo "DRY: chown root:root $INSTALL_BIN; chmod 755 $INSTALL_BIN"
  else
    _run_as_root mkdir -p "$(dirname "$INSTALL_BIN")"
    _run_as_root cp -f "$MNPASS_SRC" "$INSTALL_BIN"
    _run_as_root chown root:root "$INSTALL_BIN"
    _run_as_root chmod 755 "$INSTALL_BIN"
  fi
  echo "mnpass installed."
}

# Create wordlist dir, optionally copy user lists
install_wordlists_dir() {
  echo "Creating wordlist directory: $DEFAULT_WORDLIST_DIR"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY: mkdir -p $DEFAULT_WORDLIST_DIR"
  else
    _run_as_root mkdir -p "$DEFAULT_WORDLIST_DIR"
    _run_as_root chmod 755 "$DEFAULT_WORDLIST_DIR"
    _run_as_root chown root:root "$DEFAULT_WORDLIST_DIR"
  fi

  if [ -n "$USER_WORDLISTS" ]; then
    if [ ! -d "$USER_WORDLISTS" ]; then
      echo "Error: --user-wordlists path not found: $USER_WORDLISTS" >&2
      exit 4
    fi
    echo "Copying .txt files from $USER_WORDLISTS to $DEFAULT_WORDLIST_DIR"
    shopt -s nullglob 2>/dev/null || true
    files=("$USER_WORDLISTS"/*.txt)
    if [ "${#files[@]}" -eq 0 ]; then
      echo "No .txt files found in $USER_WORDLISTS; skipping copy."
    else
      for f in "${files[@]}"; do
        dest="$DEFAULT_WORDLIST_DIR/$(basename "$f")"
        if [ "$DRY_RUN" -eq 1 ]; then
          echo "DRY: cp '$f' '$dest' && chown root:root '$dest' && chmod 644 '$dest'"
        else
          _run_as_root cp -f "$f" "$dest"
          _run_as_root chown root:root "$dest"
          _run_as_root chmod 644 "$dest"
        fi
      done
    fi
  else
    echo "No user wordlists provided; directory created and left empty."
  fi
}

# Install man page if present
install_manpage() {
  if [ ! -f "$MAN_SRC" ]; then
    echo "No man page source found at $MAN_SRC; skipping man installation."
    return
  fi
  MAN_DIR="/usr/local/share/man/man1"
  MAN_DEST="$MAN_DIR/mnpass.1"
  echo "Installing man page -> $MAN_DEST"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY: mkdir -p $MAN_DIR"
    echo "DRY: cp $MAN_SRC $MAN_DEST"
    echo "DRY: gzip -f $MAN_DEST"
    echo "DRY: mandb (may require sudo)"
  else
    _run_as_root mkdir -p "$MAN_DIR"
    _run_as_root cp -f "$MAN_SRC" "$MAN_DEST"
    _run_as_root gzip -f "$MAN_DEST"
    # update man db if available
    if command -v mandb >/dev/null 2>&1; then
      echo "Updating man database (may take a moment)..."
      _run_as_root mandb >/dev/null 2>&1 || true
    fi
  fi
  echo "Man page installed."
}

# Basic verification helper
verify_install() {
  echo ""
  echo "Verification (basic):"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY RUN - skipping verification commands."
    return
  fi
  if command -v mnpass >/dev/null 2>&1; then
    echo "- mnpass is on PATH: $(command -v mnpass)"
    echo "- Running 'mnpass --list' (non-destructive):"
    pn="$(mktemp)"
    mnpass --list >"$pn" 2>&1 || true
    sed -n '1,50p' "$pn"
    rm -f "$pn"
  else
    echo "- mnpass is not found on PATH."
  fi
  echo "- Wordlist dir contents:"
  ls -1 "$DEFAULT_WORDLIST_DIR" || true
  echo ""
  echo "Install complete."
}

# Execute steps
install_mnpass
install_wordlists_dir
install_manpage
verify_install

exit 0
