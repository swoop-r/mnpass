#!/usr/bin/env bash
# uninstall.sh - Removes mnpass from system paths and man pages
# Enhanced: produces a clean summary of actions on exit.
#
# Usage:
#   ./uninstall.sh          # interactive (prompts before removing wordlists)
#   ./uninstall.sh --yes    # non-interactive, remove wordlists without prompt

set -euo pipefail

BIN_DIR="/usr/local/bin"
MAN_DIR="/usr/local/share/man/man1"
WORDLIST_DIR="/usr/local/share/wordlists"
APP_NAME="mnpass"
AUTO_YES=0

# Parse optional arg --yes
for arg in "$@"; do
  case "$arg" in
    --yes) AUTO_YES=1 ;;
    --help|-h)
      cat <<EOF
Usage: $(basename "$0") [--yes]

--yes    : run non-interactively and remove wordlists without prompting
--help   : show this message
EOF
      exit 0
      ;;
    *) ;;
  esac
done

# Arrays to record actions for summary
deleted_items=()
not_found_items=()
kept_items=()

# sudo wrapper
_run_as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    if command -v sudo >/dev/null 2>&1; then
      sudo "$@"
    else
      echo "Error: root privileges required but sudo not available." >&2
      exit 2
    fi
  fi
}

echo "🔧 Uninstalling ${APP_NAME}..."

# Remove executable
if [ -f "${BIN_DIR}/${APP_NAME}" ]; then
  echo "🗑️ Removing executable: ${BIN_DIR}/${APP_NAME}"
  _run_as_root rm -f "${BIN_DIR}/${APP_NAME}"
  deleted_items+=("${BIN_DIR}/${APP_NAME}")
else
  echo "⚠️ Not found: ${BIN_DIR}/${APP_NAME}"
  not_found_items+=("${BIN_DIR}/${APP_NAME}")
fi

# Remove man page (both uncompressed and compressed)
MAN_FILE_UNZ="${MAN_DIR}/${APP_NAME}.1"
MAN_FILE_GZ="${MAN_DIR}/${APP_NAME}.1.gz"
if [ -f "$MAN_FILE_UNZ" ] || [ -f "$MAN_FILE_GZ" ]; then
  echo "🗑️ Removing man page in ${MAN_DIR}..."
  if [ -f "$MAN_FILE_UNZ" ]; then
    _run_as_root rm -f "$MAN_FILE_UNZ"
    deleted_items+=("$MAN_FILE_UNZ")
  fi
  if [ -f "$MAN_FILE_GZ" ]; then
    _run_as_root rm -f "$MAN_FILE_GZ"
    deleted_items+=("$MAN_FILE_GZ")
  fi

  # attempt to update man db (best effort)
  if command -v mandb >/dev/null 2>&1; then
    echo "📘 Updating man database (mandb)..."
    if _run_as_root mandb >/dev/null 2>&1; then
      echo "✔ mandb updated."
    else
      echo "⚠️ mandb update failed (non-fatal)."
    fi
  else
    echo "ℹ mandb not available; skip updating man database."
  fi
else
  echo "⚠️ No man page found in ${MAN_DIR}."
  not_found_items+=("$MAN_FILE_UNZ")
fi

# Wordlists directory removal (prompt unless --yes)
if [ -d "$WORDLIST_DIR" ]; then
  if [ "$AUTO_YES" -eq 1 ]; then
    confirm="y"
  else
    echo "⚠️ Detected wordlist directory: ${WORDLIST_DIR}"
    read -r -p "Do you want to remove the entire wordlist directory and its contents? (y/N): " confirm
  fi

  if [[ "$confirm" =~ ^[Yy]$ ]]; then
    echo "🗑️ Removing ${WORDLIST_DIR} and its contents..."
    _run_as_root rm -rf "${WORDLIST_DIR}"
    deleted_items+=("${WORDLIST_DIR}")
  else
    echo "✅ Keeping ${WORDLIST_DIR} (left intact)."
    kept_items+=("${WORDLIST_DIR}")
  fi
else
  echo "⚠️ No wordlist directory found at ${WORDLIST_DIR}."
  not_found_items+=("${WORDLIST_DIR}")
fi

# Final summary
echo ""
echo "==== UNINSTALL SUMMARY ===="

if [ ${#deleted_items[@]} -gt 0 ]; then
  echo "Removed (${#deleted_items[@]}):"
  for f in "${deleted_items[@]}"; do
    printf "  - %s\n" "$f"
  done
else
  echo "Removed: none"
fi

if [ ${#kept_items[@]} -gt 0 ]; then
  echo ""
  echo "Kept (${#kept_items[@]}):"
  for f in "${kept_items[@]}"; do
    printf "  - %s\n" "$f"
  done
fi

if [ ${#not_found_items[@]} -gt 0 ]; then
  echo ""
  echo "Not found (${#not_found_items[@]}):"
  for f in "${not_found_items[@]}"; do
    printf "  - %s\n" "$f"
  done
fi

echo ""
echo "✅ Uninstall completed."
exit 0
