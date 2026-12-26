# FastShare

**Move photos from your phone to your PC over Home Wi-Fi — no WhatsApp, no cloud, no compression, no extra phone permissions.**

Built in **[Blood](https://github.com/anomalyco/blood)** as a fast, simple desktop app for everyday (non-technical) users on **Linux, Windows, and macOS**, working with **iPhone, iPad, and Android**.

> [!WARNING]
> **Home Wi-Fi Only (v1 Security Notice)**
> **FastShare v1 works strictly over your local Home Wi-Fi network.** It does **not** use the internet or any cloud server.
> - **Why:** The [Blood programming language](https://github.com/anomalyco/blood) is currently in **pre-alpha**, and its built-in networking/TLS stack has not yet been security-audited. Do **not** expose FastShare directly to the public internet or port-forward it on your router.
> - **5G / Away-from-Home Sync:** Remote syncing over 5G (through an audited encrypted tunnel such as Tailscale or WireGuard) is planned for a **future version** — see [docs/ROADMAP_5G.md](docs/ROADMAP_5G.md).
> - Photos taken outside automatically wait on your phone and sync once you reconnect to your Home Wi-Fi (when using the iOS Shortcut Automation).

---

## Why FastShare?

- **No more sending photos to yourself on WhatsApp** — full original quality preserved (`.JPG`, `.PNG`, `.HEIC`, `.WEBP`, `.GIF`, `.AVIF`, `.MP4`, `.MOV`, `.M4V`).
- **Strictly photo gallery only** — never requests camera, microphone, contacts, location, or cloud permissions.
- **Simple desktop window** — double-click to open, see your pairing link, approve your phone with a **6-digit PIN**, and click **Open Folder** (`~/Pictures/FastShare`).
- **3 Non-Destructive Display Tabs inside FastShare** (nothing changes inside your phone):
  1. **Transfer Order** — exact order photos arrived from your phone.
  2. **By Date** — grouped chronologically (`YYYY-MM-DD`).
  3. **By Device / Type** — grouped by source device and media type (`iPhone • Photos`, `iPhone • Videos`, etc.).
- **Two Transfer Modes:**
  - **Copy & Keep Both** *(safe default)* — saves an untouched copy on your PC and leaves your phone untouched.
  - **Move & Free Up Space** *(Copy & Delete on Phone)* — saves a SHA-256 verified copy on your PC *first*, then deletes from your phone via the iOS Shortcut's native Apple confirmation sheet. *(Browser mode always safely stays Copy & Keep Both because Safari forbids deleting from iPhone Photos.)*

---

## Quick Start

### 1. Build & Run (PC)

Requires [Blood `0.0.22`](https://github.com/anomalyco/blood) (`~/.blood/bin/blood`):

```bash
git clone https://github.com/anomalyco/FastShare.git # or your repo URL
cd FastShare
export PATH="$HOME/.blood/bin:$PATH"
make build
./dist/fastshare
```

You can also run in headless server mode (great for a home server or testing):

```bash
./dist/fastshare --headless --port 3847 --dir ~/Pictures/FastShare
```

### 2. Connect Your Phone (Home Wi-Fi)

> [!TIP]
> **Linux firewall (`ufw`) users:** If your phone cannot load the pairing page after scanning the QR code, run `./scripts/setup-firewall.sh` once to allow TCP port `3847` on **private Home Wi-Fi subnets only** (it stays blocked from the public internet).

1. Make sure your phone and PC are on the **same Home Wi-Fi**.
2. Open the pairing link shown in the **FastShare** desktop window on your iPhone (Safari) or Android (Chrome).
3. Enter a friendly device name (e.g. `My iPhone`) and tap **Request Connection**.
4. Confirm the **6-digit PIN** matches on both screens and click **Approve** on your PC.
5. Tap **Choose Photos from Gallery** — zero extra permissions asked!

### 3. Automatic Sync on iPhone (No Mac / No App Store Needed)

Apple pauses background apps on iPhone for every developer — even large apps like Immich and PhotoSync. The most reliable, Mac-free way to get automatic syncing on iPhone is **iOS Shortcuts Automation ("Run Immediately")**:

- **Camera Closed (on Home Wi-Fi)** → automatically sends newly taken photos to FastShare.
- **Joining Home Wi-Fi / Charging** → automatically sends photos you took while outside.
- **Share Sheet (`Share → FastShare`)** → send any selected photos/videos with one tap.

Follow the step-by-step guide: [docs/IOS_SHORTCUT.md](docs/IOS_SHORTCUT.md).

---

## Security & Permissions

- **Zero cloud, zero telemetry, zero external CDNs.**
- **QR/pairing token stays in the URL `#fragment`** (never sent in HTTP access logs).
- **Constant-time token comparison**, **6-digit PIN**, explicit **PC Approve** click, and one-click **Disconnect**.
- **Strict media-only magic-byte filter** — disguised scripts, executables, HTML, and SVG (`image/svg+xml`) are rejected.
- **Path traversal protection & burst-shot collision renaming** (`IMG_001 (2).heic`).
- **SHA-256 deduplication & atomic `.part` → rename writes** so interrupted transfers never leave corrupted files.

Full details: [SECURITY.md](SECURITY.md) • [docs/PERMISSIONS.md](docs/PERMISSIONS.md).

---

## Development & Tests

```bash
make check   # Typecheck & ownership check
make test    # Unit tests (media safety, auth, store views, dates)
make build   # Native binary -> dist/fastshare
```

## License

MIT — see [LICENSE](LICENSE).
