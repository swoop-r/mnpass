# mnpass

**mnpass** is a lightweight shell utility that generates mnemonic-style passphrases using `/dev/urandom` and rejection sampling — ensuring truly uniform randomness with no modulo bias. This version is adapted for OpenBSD and uses `ksh`.

---

## 🧠 Usage

**Interactive:**

```bash
mnpass
```

**Non-interactive:**

```bash
mnpass [WORDLIST_PATH] [COUNT] [SEPARATOR]

# Example:
mnpass /usr/share/dict/words 4 -
```

**Other commands:**

```bash
mnpass --list    # list available wordlists
```

---

## 📂 Wordlists

Place text wordlists (one word per line) in:

```
/usr/share/dict/
```
On OpenBSD, the base system includes a default wordlist at `/usr/share/dict/words`. You can add other wordlists to this directory or provide a full path to a wordlist file anywhere on the system.

**Example sources:**

- [BIP-39 (English)](https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt) — 2048 words
- [EFF Diceware (large)](https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt) — strip first column
- [dwyl english-words](https://github.com/dwyl/english-words)

---

## 🔒 Notes

- Uses `/dev/urandom` for secure randomness.
- Rejection sampling prevents selection bias.
- Entropy per word ≈ log₂(wordlist_size) — choose word count accordingly.
- Always verify third-party wordlists before use.

---

## 📜 License

Released under GNU GPL v3.0.  
See [LICENSE](LICENSE) for full terms.