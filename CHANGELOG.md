# Changelog

All notable changes to FastShare are documented here.

## [Unreleased]

### Security
- Eliminated all `sh -c` shell interpolation and predictable `/tmp` files in `open_folder`, `move_to_trash`, `detect_lan_ip`, and `pick_folder_native` by invoking OS binaries directly with `argv` and capturing stdout.
- Hardened `is_safe_folder_path`, added `is_safe_single_filename`, and validated `--dir` CLI arguments.
- Sanitized `Content-Disposition` filenames against header-breaking characters (`"`, `;`, `\r`, `\n`, `/`, `\`).
- Added one-time pairing token delivery (clears `issued_token` from server memory immediately after claim) and fail-closed RNG checks on approve and QR rotate routes.
- Added `Content-Security-Policy` and `X-Frame-Options: DENY` headers on the embedded app and landing site (`site/vercel.json`).
- Expanded `.gitignore` for common credential/editor patterns and added CI `gitleaks` secret scanning, Dependabot for GitHub Actions, and `node --check` validation of embedded web JS.

### Performance
- Added HTTP `Range` (`206 Partial Content`), `Accept-Ranges: bytes`, `HEAD`, and `ETag` / `If-None-Match` (`304 Not Modified`) support for media downloads, thumbnails, and state polling.
- Moved `POST /api/media/{id}/thumb` disk writes outside the global mutex and fixed a parallel upload filename overwrite race using `in_flight_names` reservation plus Phase-3 SHA-256 re-check.
- Optimized `scan_existing_media` with O(1) name/hash/hidden sets and a 32-byte magic-byte prefix read before loading full files into RAM.
- Switched `view_by_date` / `view_by_device_type` to O(N) `Map` grouping (with descending chronological date sort).
- Fixed browser blob URL memory leaks by caching only tiny 320px JPEG thumbnails and revoking unused object URLs.
- Replaced eager gallery `<video>` fetches with lightweight poster thumbnails and lazy lightbox playback, switched multi-select toggles to in-place DOM updates, and parallelized batch hide/delete actions.

### UI & UX
- Added gallery search, `All / Photos / Videos` filter, active device filter chip, `Select All / Clear All`, `Open Folder` button on PC, mobile `Disconnect` button, touch swipe navigation in the lightbox, Enter-key form submit, video play overlay, HEIC non-Safari lightbox hint, broken-image fallback, and PWA manifest/icon (`/manifest.webmanifest`, `/icon.svg`).
- Removed `user-scalable=no` from viewport meta and added `:focus-visible`, ARIA attributes, and `prefers-reduced-motion` support.
- Updated landing site (`site/index.html`) interactive preview tabs to actually regroup tiles by **Order**, **Date**, and **Device**, and added OpenGraph/Twitter meta tags.

### Fixes
- Replaced limited 9-escape `decode_pct_simple` with full RFC 3986 `percent_decode` for Unicode filenames.
- Fixed XDG Trash fallback collisions so identically named files moved to Trash don't overwrite each other.
- Fixed native `ui_app.blood` pending banner filtering, redundant tab-switch disk reads, and raw media kind labels.
- Accepted optional validated port argument in `scripts/setup-firewall.sh`.

## [0.1.0] - 2026-12-25
- Initial public release of FastShare (Home Wi-Fi only, Blood `0.0.22`, Orca dark UI, QR + PIN + Approve pairing, cached thumbnails, Remove from App & Move to Trash, Vercel download site, multi-OS CI releases).
