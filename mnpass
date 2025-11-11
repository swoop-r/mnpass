#!/usr/bin/env bash
set -euo pipefail

# mnpass - pick mnemonic words from a wordlist using rejection sampling
# Usage:
#   mnpass [WORDLIST_PATH] [COUNT] [SEPARATOR]
#   mnpass --list                        # list available system wordlists
# If no args: present an interactive prompt for choices.

DEFAULT_WORDLIST_DIR="/usr/local/share/wordlists"
FALLBACK_WORDLIST="./wordlist.txt"
DEFAULT_COUNT=3
DEFAULT_SEP="-"
BYTECOUNT=4   # 4 bytes (32 bits) per draw

usage() {
  cat <<EOF
Usage: $(basename "$0") [WORDLIST_PATH] [COUNT] [SEPARATOR]
  If no args are provided, you will be prompted to pick a wordlist and params.
  Options:
    --list    : list available wordlists in ${DEFAULT_WORDLIST_DIR}
EOF
  exit 1
}

# --list: enumerate wordlists
if [ "${1:-}" = "--list" ]; then
  if [ -d "$DEFAULT_WORDLIST_DIR" ]; then
    echo "Available wordlists in $DEFAULT_WORDLIST_DIR:"
    ls -1 "$DEFAULT_WORDLIST_DIR"
  else
    echo "No wordlist directory found at $DEFAULT_WORDLIST_DIR"
  fi
  exit 0
fi

# Positional params handling
if [ $# -ge 1 ]; then
  WORDLIST="$1"
  COUNT="${2:-$DEFAULT_COUNT}"
  SEP="${3:-$DEFAULT_SEP}"
else
  # No args: interactive selection
  if [ -d "$DEFAULT_WORDLIST_DIR" ]; then
    # present selection menu
    echo "Select a wordlist from ${DEFAULT_WORDLIST_DIR}:"
    select WFILE in "$DEFAULT_WORDLIST_DIR"/* "Use a custom path"; do
      if [ -z "$WFILE" ]; then
        echo "Invalid selection." >&2
        exit 2
      fi
      if [ "$WFILE" = "Use a custom path" ]; then
        read -r -p "Enter full path to wordlist: " WORDLIST
      else
        WORDLIST="$WFILE"
      fi
      break
    done
  else
    # fallback prompt for path
    read -r -p "Wordlist path [${FALLBACK_WORDLIST}]: " WORDLIST
    WORDLIST="${WORDLIST:-$FALLBACK_WORDLIST}"
  fi

  read -r -p "Number of words [${DEFAULT_COUNT}]: " COUNT_RAW
  COUNT="${COUNT_RAW:-$DEFAULT_COUNT}"

  read -r -p "Separator [${DEFAULT_SEP}]: " SEP
  SEP="${SEP:-$DEFAULT_SEP}"
fi

# Basic validation
if [ ! -f "$WORDLIST" ]; then
  echo "Error: wordlist not found at '$WORDLIST'." >&2
  exit 3
fi

if ! [[ "$COUNT" =~ ^[0-9]+$ ]] || [ "$COUNT" -le 0 ]; then
  echo "Invalid number of words: $COUNT" >&2
  exit 4
fi

# Load wordlist: strip empty lines and leading/trailing whitespace
mapfile -t WORDS < <(grep -E '^[[:space:]]*[^[:space:]]+' "$WORDLIST" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')

N=${#WORDS[@]}
if [ "$N" -eq 0 ]; then
  echo "Wordlist appears empty after filtering: $WORDLIST" >&2
  exit 5
fi

# Precompute MAX and LIMIT for rejection sampling
MAX=1
for _ in $(seq 1 $BYTECOUNT); do MAX=$(( MAX * 256 )); done
LIMIT=$(( (MAX / N) * N ))

pick_index() {
  # returns index 0..N-1 via rejection sampling
  while :; do
    R=$(od -An -N${BYTECOUNT} -tu${BYTECOUNT} /dev/urandom | tr -d '[:space:]')
    # ensure numeric
    if ! [[ "$R" =~ ^[0-9]+$ ]]; then continue; fi
    if [ "$R" -lt "$LIMIT" ]; then
      echo $(( R % N ))
      return
    fi
    # otherwise reject and retry
  done
}

# Pick words
result=()
for i in $(seq 1 "$COUNT"); do
  idx=$(pick_index)
  result+=("${WORDS[$idx]}")
done

# Print joined result and guarantee trailing newline
( IFS="$SEP"; printf '%s\n' "${result[*]}" )

