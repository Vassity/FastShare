[![BloodPkg](https://bloodpkg.org/badge/vassity/fastshare.svg)](https://bloodpkg.org/pkg/vassity/fastshare/)

<p align="center">
  <img src="assets/banner.svg" alt="FastShare — Fast Home Wi-Fi photo sync between phone and PC" width="100%" />
</p>

<p align="center">
  <strong><a href="https://fastshare-vassity.vercel.app">fastshare-vassity.vercel.app</a></strong> · Stop sending photos to yourself on WhatsApp.<br/>
  A fast, minimalist, zero-cloud photo app built in <a href="https://github.com/anomalyco/blood">Blood</a> — connecting your iPhone, Android, and PC over your Home Wi-Fi in full original quality.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.1.1-1f1f22?style=flat-square" alt="Version 0.1.1" />
  <img src="https://img.shields.io/badge/language-Blood_0.0.28-1f1f22?style=flat-square" alt="Blood 0.0.28" />
  <img src="https://img.shields.io/badge/network-Home_Wi--Fi_Only-4cc38a?style=flat-square" alt="Home Wi-Fi Only" />
  <img src="https://img.shields.io/badge/license-MIT-1f1f22?style=flat-square" alt="MIT License" />
</p>

> [!WARNING]
> **Home Wi-Fi Only (v0.1 Security Notice)**
> **FastShare v0.1 works strictly on your local Home Wi-Fi network.** It does **not** use the internet or any cloud server.
> - **Why:** The [Blood programming language](https://github.com/anomalyco/blood) is currently in **pre-alpha**, and its built-in networking/TLS stack has not yet been security-audited. Use FastShare **only on your private Home Wi-Fi** (not café/hotel Wi-Fi), and **never forward port `3847` on your router**.
> - **5G / Away-from-Home Sync:** Remote syncing over 5G through an audited encrypted tunnel (Tailscale / WireGuard) is planned for **v2** — see [docs/ROADMAP_5G.md](docs/ROADMAP_5G.md).

---

## Features

- **Minimalist Dark App UI** — clean matte grey/black Orca layout across both the web app (left sidebar rail on PC, thumb-friendly bottom bar on phone) and the native desktop window.
- **One-Tap Launch & Saved Phones** — open straight to your **Saved Phones** list and a **real scannable QR code** (pure inline SVG, zero external CDNs).
- **Fast Transfers & Instant Previews** —
  - Instant local thumbnail previews appear the millisecond you pick photos.
  - **4× parallel uploads** over Home Wi-Fi with live byte-weighted progress, **`MB/s` speed, and ETA** (zero-copy durable atomic writes on the server).
  - Lightweight **`320px` cached JPEG thumbnails** (shown for both photos and uploaded videos across PC and phone!) keep the gallery blazing fast while storing and downloading **100% untouched original files** (up to **256 MB** per upload).
  - HTTP **`Range` (`206 Partial Content`)**, **`HEAD`**, and **`ETag` / `304 Not Modified`** support for smooth iOS Safari video seeking and near-zero idle polling overhead.
  - Compact **Gallery Stats Strip** (`photos · videos · total size`), tile **hover metadata scrim**, gallery **search**, **Photos/Videos filter**, **Select All**, active device filter chip, **Open Folder** button, phone **Disconnect** button, keyboard-accessible tiles, and touch-swipe fullscreen viewer with **`1× / 2×` zoom**, PC **Copy Image**, and keyboard shortcuts (`←` / `→` / `Z` / `Esc` / `Delete`).
  - **PWA manifest & app icon** (`/manifest.webmanifest`, `/icon.svg`) so **Add to Home Screen** looks and feels like a real app.
- **3 Non-Destructive Display Tabs** *(never alters folders inside your phone)*:
  1. **Transfer Order** — exact sequence photos arrived.
  2. **By Date** — grouped chronologically (`YYYY-MM-DD`).
  3. **By Device / Type** — grouped by device and photo/video type.
- **Safe Removal vs Move to Trash** —
  - **`Remove from App`** (on **both phone & PC**, multi-select `Select → Remove from App (N)`, and right-click) removes a photo **only from the FastShare app** — your file stays safe on both your PC and your phone.
  - **`Move to Trash`** (PC-only right-click, lightbox, and multi-select `Move to Trash (N)`) moves the file safely to your computer's **Trash / Recycle Bin** so mistakes are recoverable (`gio trash` / `trash-put` / XDG Trash on Linux, Finder Trash on macOS).
- **Auto-Scan Existing Files** — any supported photo/video already placed inside `~/Pictures/FastShare` appears automatically on startup.
- **Strictly Photo Gallery Only** — accepts only `JPG`, `PNG`, `GIF`, `WEBP`, `HEIC`, `HEIF`, `AVIF`, `MP4`, `MOV`, and `M4V` (verified by magic bytes). Disguised scripts, executables, HTML, and SVG (`image/svg+xml`) are rejected.

---

## Quick Start

### 1. Build & Run (PC)

Requires [Blood `0.0.28`](https://github.com/anomalyco/blood) (`~/.blood/bin/blood`):

```bash
git clone https://github.com/Vassity/FastShare.git
cd FastShare
export PATH="$HOME/.blood/bin:$PATH"
make build-headless
./dist/fastshare --headless --port 3847
```

FastShare prints two URLs in the terminal:
- **PC app URL:** `http://127.0.0.1:3847/#host=...` *(open on your computer only — never share)*
- **Phone pairing URL:** shown as a scannable **QR code** inside the PC app window.

Default storage folder: `~/Pictures/FastShare` (override anytime with `--dir /path/to/folder`).

### 2. Linux Firewall (`ufw`) — One-Time Home Wi-Fi Rule

If your Linux PC has `ufw` active and your phone cannot load the page after scanning the QR code, run:

```bash
./scripts/setup-firewall.sh
```

This allows TCP port `3847` **strictly on private Home Wi-Fi subnets** (`192.168.0.0/16`, `10.0.0.0/8`, `172.16.0.0/12`). The public internet stays blocked.

### 3. Connect Your iPhone or Android

1. Keep your phone and PC on the **same Home Wi-Fi**.
2. Scan the **QR code** shown on your PC with your phone's Camera.
3. Enter a device name (e.g. `My iPhone`) and tap **Connect**.
4. Confirm the **6-digit PIN** matches on both screens and click **Approve** on your PC.
5. *(Recommended)* Make it feel like a real app with no browser bar:
   - **iPhone Safari:** **Share → Add to Home Screen**
   - **Android Chrome:** **Menu (⋮) → Install app / Add to Home Screen**

### 4. Automatic Sync on iPhone (No Mac Required)

Want photos you take to flow to your PC automatically? Follow our step-by-step **iOS Shortcuts Automation ("Run Immediately")** guide — includes both **Copy & Keep Both** and **Move & Free Up Space (verified SHA-256 first)**: [docs/IOS_SHORTCUT.md](docs/IOS_SHORTCUT.md).

---

## Recording a Video / Sharing Screenshots? (Privacy FAQ)

- **Is `http://192.168.x.x:3847` safe to show on YouTube?** **Yes.** `192.168.x.x`, `10.x.x.x`, and `172.16.x.x` are **private home-network addresses** (RFC 1918). Nobody on the internet can reach your PC or locate your home from them. *(Only blur your **public IP** from ISP/what-is-my-ip sites.)*
- **Is the QR code safe to show on video?** **Yes.** It only works on your physical Home Wi-Fi, requires your manual **Approve** click, and rotates every restart. After recording, click **Refresh QR** to invalidate the filmed code immediately.
- **What should stay private?** Your PC-only `#host=...` URL (FastShare automatically strips it from the address bar on load) and any personal photos you don't want public.

---

## Security & Documentation

- [SECURITY.md](SECURITY.md) — Threat model, magic-byte allowlist, token lifecycle, and reporting.
- [docs/PERMISSIONS.md](docs/PERMISSIONS.md) — Complete permission audit across Web, iOS Shortcut, and Phase 2 native roadmap.
- [docs/IOS_SHORTCUT.md](docs/IOS_SHORTCUT.md) — Auto-sync & Move-After-Verify setup for iPhone.
- [docs/ROADMAP_5G.md](docs/ROADMAP_5G.md) — Planned v2 encrypted remote sync over 5G.

## Development & Tests

```bash
make check           # Typecheck & ownership verification
make test            # Run all unit tests
make verify-js       # Check embedded web UI JS syntax with node
make verify-secrets  # Scan git history with gitleaks (if installed)
make build-headless  # Build native Blood binary -> dist/fastshare
make build           # Build with wgpu-native renderer (~/.local/wgpu-native)
```

## License

MIT — see [LICENSE](LICENSE).
