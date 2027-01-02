# Security Policy & Threat Model

> [!WARNING]
> **Home Wi-Fi Only (v0.1)**
> FastShare v0.1 is built with **[Blood `0.0.28`](https://github.com/anomalyco/blood)**, which is **pre-alpha** with unaudited networking/TLS primitives.
> **Do not expose FastShare directly to the public internet or forward ports on your router.**
> Remote/5G access is planned for a future version using an audited encrypted tunnel (see [docs/ROADMAP_5G.md](docs/ROADMAP_5G.md)).

## Security Guarantees in v0.1

1. **Strictly Home Wi-Fi (Local LAN Only)**
   - Zero cloud relays, zero telemetry, zero external font/JS CDNs.
   - `./scripts/setup-firewall.sh` adds `ufw` rules restricted exclusively to private RFC 1918 LAN subnets (`192.168.0.0/16`, `10.0.0.0/8`, `172.16.0.0/12`).
2. **Pairing & Device Authorization**
   - Ephemeral random pairing token passed via URL `#fragment` (never leaked in server logs or `Referer` headers).
   - Separate PC-only ephemeral `host_key` required for approving/denying phones, revoking devices, rotating the QR code, and deleting files from disk. Automatically stripped from the browser address bar on load.
   - Browser media/download/thumbnail requests authenticate via **`HttpOnly; SameSite=Strict; Path=/api/media`** session cookies (`POST /api/auth/session` / `POST /api/auth/logout`), keeping secrets out of URL query strings, browser history, and download metadata. Header auth (`X-FastShare-Key`, `X-FastShare-Host`, `Authorization: Bearer`) remains available for iOS Shortcuts and API scripts.
   - State-changing `POST` requests validate the browser `Origin` header against `Host` when present, and the HTTP server sets `read_progress_ms` (`15s`) against slow-drip clients.
   - Constant-time token comparison (`ct_eq`) and rejection-sampled 6-digit PIN generation (`random_pin`).
   - Pending pairing requests expire after **5 minutes**, and approved session tokens use **one-time delivery** (cleared from server memory on first retrieval).
   - Session tokens are stored hashed with **SHA-256** (`.fastshare/index.json` inside `0700` owner-only `.fastshare/` directories).
   - Clicking **Disconnect** revokes a device immediately (`401 Unauthorized` on subsequent requests) and clears its session cookie.
   - The web UI serves strict security headers (`Cache-Control: no-store`, `Content-Security-Policy`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `X-Content-Type-Options: nosniff`).
3. **Verified File Allowlist & Safe Document Serving**
   - Every upload (and thumbnail upload, capped at 256 KB and restricted strictly to images) is inspected by leading magic bytes before saving; folder scans inspect a 512-byte prefix with `OpenHow.ReadNonBlockNoFollow` and skip dotfiles and `.part` files.
   - Allowed images: `JPEG`, `PNG`, `GIF`, `WEBP`, `HEIC`, `HEIF`, `AVIF`, `BMP`, `TIFF`.
   - Allowed video: `MP4`, `MOV`, `M4V`, `WEBM`, `MKV`, `3GP`, `AVI`, `OGV`, `WMV`.
   - Allowed audio: `MP3`, `M4A`, `M4B`, `M4P`, `WAV`, `FLAC`, `OGG`, `OPUS`, `AAC`, `AIFF`, `CAF`, `MIDI`, `WMA`, `AMR` (`#!AMR\n`).
   - Allowed documents & archives: `PDF`, `RTF`, `ZIP`, Office/eBook ZIP formats (`DOCX`, `XLSX`, `PPTX`, `ODT`, `ODS`, `ODP`, `EPUB`, `CBZ`), legacy OLE2 (`DOC`, `XLS`, `PPT` only — blocks `.msi`), `7Z`, `RAR`, `GZ` / `TGZ` / `TAR.GZ`, `XZ`, `ZST`, `TAR`, and safe plain-text/data (`TXT`, `MD`, `CSV`, `JSON`, `LOG`, `SRT`, `VTT` with no NUL/binary bytes, leading `<`, or `#!`).
   - Documents and archives are always served with **`Content-Disposition: attachment`**, **`Content-Security-Policy: sandbox`**, and **`X-Content-Type-Options: nosniff`**. Unknown ZIP subtypes (e.g. `.apk`, `.jar`) are coerced to `.zip`.
   - Rejected (`415 Unsupported File Type`): `SVG` (`image/svg+xml` XSS risk), `HTML`, `XML`, shell/interpreter scripts (`#!` except exact `#!AMR\n`), `ELF` binaries, executables, `.msi` installers, and disguised HTML/scripts renamed to `.txt`.
4. **Filesystem Safety, OS Integration & Integrity**
   - Filenames are percent-decoded with full RFC 3986 handling (mapping `/` and `\` to `_`), stripped of directory segments (`../`, `\\`), null bytes, and reserved punctuation; extensions are always rewritten to match verified types (preserving compound `.tar.gz`), and `Content-Disposition` filenames are sanitized against header-breaking bytes.
   - Native OS integrations (`open_folder`, `move_to_trash`, `detect_lan_ip`, `pick_folder_native`) invoke executables directly with `argv` arrays — zero shell interpolation (`sh -c`) and zero predictable `/tmp` files.
   - Media reads reject symlinks (`OpenHow.ReadNonBlockNoFollow`), validate single-segment filenames, and support HTTP `Range` (`206`), `HEAD` with exact `Content-Length`, and `ETag` (`304`).
   - Atomic durable writes commit files into the active folder only after completion. Parallel uploads reserve unique filenames atomically in memory to prevent overwrites.
   - **`POST /api/host/rescan`** requires the PC-only `host_key` and hashes newly dropped files outside the state mutex.
   - **`Remove from app`** (`/api/media/{id}/hide`) only updates FastShare's index and `.fastshare/hidden.txt` — original files stay untouched on both PC and phone.
   - `verified: true` and the `sha256` digest are only returned after the durable write succeeds, protecting **Move & Free Up Space** workflows from data loss.
5. **Safe to Record on Video**
   - Private `192.168.x.x` addresses cannot be routed from the internet.
   - Filmed QR pairing tokens can be invalidated instantly via **Refresh QR** or restarting the server.

## Reporting a Vulnerability

Please open a private GitHub Security Advisory on the repository (or contact the maintainer directly before public disclosure).
