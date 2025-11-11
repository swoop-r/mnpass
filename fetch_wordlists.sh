#!/usr/bin/env bash
# fetch_wordlists.sh
# Download selected free wordlists and install into /usr/local/share/wordlists
# Usage: ./fetch_wordlists.sh
set -euo pipefail

DESTDIR="/usr/local/share/wordlists"
TMPDIR="$(mktemp -d)"
SUDO=$(command -v sudo || :)

cleanup() {
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "Preparing to install wordlists into $DESTDIR (requires sudo for final install)."
echo "Temporary workdir: $TMPDIR"
mkdir -p "$TMPDIR"

# Check for curl
if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl required. Install curl and re-run." >&2
  exit 1
fi

# Download sources (to tmp), process, then move into place with sudo
echo "1) Downloading BIP-39 English (2048 words)..."
curl -fsSL -o "$TMPDIR/bip39_english.txt" \
  https://raw.githubusercontent.com/bitcoin/bips/master/bip-0039/english.txt
wc -l "$TMPDIR/bip39_english.txt"

echo "2) Downloading EFF large Diceware (will strip index column)..."
curl -fsSL -o "$TMPDIR/eff_large_raw.txt" \
  https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt
awk '{print $2}' "$TMPDIR/eff_large_raw.txt" > "$TMPDIR/eff_large.txt"
wc -l "$TMPDIR/eff_large.txt"

echo "3) Downloading words_alpha (large corpus)..."
curl -fsSL -o "$TMPDIR/words_alpha.txt" \
  https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt
# normalize CRLF if present
tr -d '\r' < "$TMPDIR/words_alpha.txt" > "$TMPDIR/words_alpha.clean.txt"
mv "$TMPDIR/words_alpha.clean.txt" "$TMPDIR/words_alpha.txt"
wc -l "$TMPDIR/words_alpha.txt"

echo "4) Downloading kklash 4096 (curated 4096 list)..."
curl -fsSL -o "$TMPDIR/kklash4096.txt" \
  https://raw.githubusercontent.com/kklash/wordlist4096/main/wordlist4096.txt || \
  echo "Warning: kklash download failed (URL may not exist)."
if [ -f "$TMPDIR/kklash4096.txt" ]; then
  wc -l "$TMPDIR/kklash4096.txt"
fi

# Create destination (as root)
echo "Creating destination directory $DESTDIR"
$SUDO mkdir -p "$DESTDIR"
$SUDO chmod 755 "$DESTDIR"

# Move files into /usr/local/share/wordlists with safe perms
echo "Installing wordlists to $DESTDIR"
for f in bip39_english.txt eff_large.txt words_alpha.txt kklash4096.txt; do
  if [ -f "$TMPDIR/$f" ]; then
    dest="$DESTDIR/$f"
    echo " - installing $f -> $dest"
    $SUDO cp -f "$TMPDIR/$f" "$dest"
    $SUDO chown root:root "$dest"
    $SUDO chmod 644 "$dest"
  else
    echo " - skipping $f (not present)"
  fi
done

echo ""
echo "Installed files in $DESTDIR:"
$SUDO ls -lh "$DESTDIR" || true

echo ""
echo "Done. Quick sanity counts:"
for f in bip39_english.txt eff_large.txt words_alpha.txt kklash4096.txt; do
  dest="$DESTDIR/$f"
  if $SUDO test -f "$dest"; then
    echo -n "$f: "
    $SUDO wc -l "$dest"
  fi
done

echo ""
echo "Tip: run 'mnpass --list' to see available wordlists."
