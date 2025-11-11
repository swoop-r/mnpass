# mnpass

**mnpass** is a lightweight shell utility that generates mnemonic-style passphrases using `/dev/urandom` and rejection sampling — ensuring truly uniform randomness with no modulo bias.

---

## ⚙️ Installation

```bash
chmod +x mnpass
sudo mv mnpass /usr/local/bin/mnpass
sudo mkdir -p /usr/local/share/wordlists
Or use the included installer:

bash
Copy code
./install.sh
To uninstall:

bash
Copy code
./uninstall.sh
🧠 Usage
Interactive:

bash
Copy code
mnpass
Non-interactive:

bash
Copy code
mnpass [WORDLIST_PATH] [COUNT] [SEPARATOR]
# Example:
mnpass /usr/local/share/wordlists/bip39_english.txt 12 -
Other commands:

bash
Copy code
mnpass --list    # list available wordlists
mnpass --help    # show usage info
📂 Wordlists
Place text wordlists (one word per line) in:

swift
Copy code
/usr/local/share/wordlists/
Example sources:

BIP-39 (English) — 2048 words

EFF Diceware (large) — strip first column

dwyl english-words

🔒 Notes
Uses /dev/urandom for secure randomness.

Rejection sampling prevents selection bias.

Entropy per word ≈ log2(wordlist_size) — choose word count accordingly.

Always verify third-party wordlists before use.

📜 License
Released under GNU GPL v3.0.
See LICENSE for full terms.