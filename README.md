# mnpass

**mnpass** is a lightweight shell utility that generates mnemonic-style passphrases using `/dev/urandom` and rejection sampling — ensuring truly uniform randomness with no modulo bias.

---

## ⚙️ Installation

```bash
chmod +x mnpass
sudo mv mnpass /usr/local/bin/mnpass
sudo mkdir -p /usr/local/share/wordlists
```

Or use the included installer:

```bash
./install.sh
```

**Fetch wordlists:**

```bash
./fetch_wordlists.sh
```

This script automatically downloads freely available public wordlists (BIP-39, EFF Diceware, etc.) to `/usr/local/share/wordlists/`.

To uninstall:

```bash
./uninstall.sh
```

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
mnpass /usr/local/share/wordlists/bip39_english.txt 12 -
```

**Other commands:**

```bash
mnpass --list    # list available wordlists
mnpass --help    # show usage info
```

---

## 📂 Wordlists

Place text wordlists (one word per line) in:

```
/usr/local/share/wordlists/
```

**Example sources:**

- [BIP-39 (English)](https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt) — 2048 words
- [EFF Diceware (large)](https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt) — strip first column
- [dwyl english-words](https://github.com/dwyl/english-words)

Use the included `fetch_wordlists.sh` script to automatically download these lists.

**Future additions:**

A local rare word list generator script is planned to help create custom wordlists.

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