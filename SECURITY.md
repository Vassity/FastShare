# Security Policy & Threat Model

> [!WARNING]
> **Home Wi-Fi Only (v1)**
> FastShare v1 is built with **[Blood `0.0.22`](https://github.com/anomalyco/blood)**, which is **pre-alpha** with unaudited networking/TLS primitives.
> **Do not expose FastShare directly to the public internet or forward ports on your router.**
> Remote/5G access is planned for a future version using an audited encrypted tunnel (see [docs/ROADMAP_5G.md](docs/ROADMAP_5G.md)).

## Security Guarantees in v0.1

1. **Strictly Home Wi-Fi (Local LAN Only)**
   - Zero cloud relays, zero telemetry, zero external font/JS CDNs.
   - `./scripts/setup-firewall.sh` adds `ufw` rules restricted exclusively to private RFC 1918 LAN subnets (`192.168.0.0/16`, `10.0.0.0/8`, `172.16.0.0/12`).
2. **Pairing & Device Authorization**
   - Ephemeral random pairing token passed via URL `#fragment` (never leaked in server logs or `Referer` headers).
   - Separate PC-only ephemeral `host_key` required for approving/denying phones, revoking devices, rotating the QR code, and deleting files from disk. Automatically stripped from the browser address bar on load.
   - Constant-time token comparison (`ct_eq`).
   - 6-digit PIN shown on both phone and PC with explicit **Approve** / **Deny** on the PC.
   - Pending pairing requests expire after **5 minutes**.
   - Session tokens are stored hashed with **SHA-256** (`.fastshare/index.json`).
   - Clicking **Disconnect** revokes a device immediately (`401 Unauthorized` on subsequent requests).
3. **Strict Media-Only Validation**
   - Every upload (and thumbnail upload, capped at 256 KB) is inspected by leading magic bytes before saving.
   - Allowed: `JPEG`, `PNG`, `GIF`, `WEBP`, `HEIC`, `HEIF`, `AVIF`, `MP4`, `MOV`, `M4V`.
   - Rejected: SVG (`image/svg+xml` XSS risk), HTML, XML, shell scripts, executables, and arbitrary files (`415 Unsupported Media Type`).
4. **Filesystem Safety & Integrity**
   - Filenames are stripped of directory segments (`../`, `\\`), null bytes, and reserved punctuation; extensions are always rewritten to match verified magic bytes.
   - Atomic writes write to `.fastshare/tmp/<id>.part` first and rename into `~/Pictures/FastShare/` only after completion.
   - **`Remove from app`** (`/api/media/{id}/hide`) only updates FastShare's index and `.fastshare/hidden.txt` — original files stay untouched on both PC and phone.
   - `verified: true` and the `sha256` digest are only returned after the atomic rename succeeds, protecting **Move & Free Up Space** workflows from data loss.
5. **Safe to Record on Video**
   - Private `192.168.x.x` addresses cannot be routed from the internet.
   - Filmed QR pairing tokens can be invalidated instantly via **Refresh QR** or restarting the server.

## Reporting a Vulnerability

Please open a private GitHub Security Advisory on the repository (or contact the maintainer directly before public disclosure).
