# Changelog

All notable changes to FastShare are documented here.

## [0.2.0] - 2027-01-02

### Features
- **Audio, Video, Image & Document Support:** Expanded `detect_file` (magic-byte verified with safe filename hints) to accept:
  - **Audio:** `MP3` (ID3v2, raw MPEG Layer I/II/III frame sync, and zero-padded MP3s), `M4A`, `M4B`, `M4P`, `WAV`, `FLAC`, `OGG`, `OPUS`, `AAC` (ADTS), `AIFF`, `CAF`, `MIDI`, `WMA`, and exact `AMR` (`#!AMR\n`).
  - **Images:** Added `BMP` (zero-reserved header check) and `TIFF` alongside `JPG`, `PNG`, `GIF`, `WEBP`, `HEIC`, `HEIF`, and `AVIF`.
  - **Videos:** Added `WEBM`, `MKV`, `3GP`, `AVI`, `OGV` (Theora), and `WMV` alongside `MP4`, `MOV`, and `M4V`.
  - **Documents & Archives:** `PDF`, `RTF`, `ZIP`, Office/eBook ZIP formats (`DOCX`, `XLSX`, `PPTX`, `ODT`, `ODS`, `ODP`, `EPUB`, `CBZ`), legacy OLE2 (`DOC`, `XLS`, `PPT` — blocks `.msi`), `7Z`, `RAR`, `GZ` / `TGZ` / `TAR.GZ`, `XZ`, `ZST`, `TAR` (`ustar`), and safe text/data (`TXT`, `MD`, `CSV`, `JSON`, `LOG`, `SRT`, `VTT`).
- **Unrestricted Folder Detection & File Picker:** Removed the `accept="image/*,video/*"` filter on the file picker so phones and PCs show MP3s, audio, PDFs, ZIPs, and documents when browsing folders.
- **Recursive Folder Drop & Upload:** Drag and drop entire folders onto the PC app (recursive `webkitGetAsEntry` traversal, capped at depth 6 / 500 files) or use **Upload Folder from Browser…** inside the Save Location modal.
- **On-Demand Folder Rescan:** Added host-only `POST /api/host/rescan` (unlocked hashing + race-safe commit) and **`↻` / Rescan** buttons in both the web app and native desktop window (`src/ui_app.blood`).
- **Built-In Audio Player & Document Preview Cards:** Added one-tap inline Play/Pause buttons on audio tiles, a full lightbox audio deck (`Space` toggles play/pause, HTTP `Range` seeking), and safe document/archive cards showing SHA-256 short fingerprints.
- **Expanded Filters, Sort & Shortcuts:** Added `All / Photos / Videos / Audio / Files` filter pills, sort selector (`Newest / Oldest / Name / Largest`), `/` shortcut to focus search, 4-way `By Device` grouping (`Photos`, `Videos`, `Audio`, `Files`), and real file `mtime` dates on folder auto-scan.

### Performance
- Maintained O(1) `id_to_pos`, `sha_to_id`, and `used_names` lookups inside `SharedState` with zero-allocation `unique_filename_two_sets` reservation during parallel uploads.
- Cached `hidden.txt` hashes in memory (`hidden_hashes`) to eliminate per-upload disk reads when re-uploading non-hidden files.
- Cached serialized JSON payloads for `GET /api/media` and `GET /api/host/state` keyed by `state_rev` (also invalidated when pending pairing requests expire).
- Returned exact `Content-Length` on `HEAD /api/media/{id}/file` (both `200` and `206` ranges) via `http.Body.SizedEmpty(len)` without reading file bytes from disk.
- Raised folder scan magic-byte sniff prefix from `32` to `512` bytes (catching `OpusHead`, `theora`, `webm`, `ustar` tar headers, and zero-padded MP3s) while skipping `.part` temp files and large unsupported binaries.
- Used `let raw: [u8] = s` byte-slice borrows in `media.blood` and `auth.blood` hot loops and reused `std.text.eq_ignore_ascii_case`.
- Batched gallery DOM renders with `DocumentFragment`, debounced search input (`60ms`), and skipped thumbnail generation/uploads for audio and document files.

### Security
- Forced `Content-Disposition: attachment` and `Content-Security-Policy: sandbox` (plus `X-Content-Type-Options: nosniff`) on all document/archive responses to prevent origin XSS.
- Continued strictly rejecting `SVG`, `HTML`, `XML`, `#!` interpreter scripts (except exact `#!AMR\n`), `ELF`, PE/executable headers, `.msi` OLE2 files, and HTML/scripts/binaries disguised as `.txt`.
- Coerced unknown ZIP subtypes (such as `.apk` or `.jar`) to `.zip`, and kept `/api/media/{id}/thumb` strictly image-only (returning `404` immediately for audio, video, and document fallbacks).

## [0.1.1] - 2026-12-30

### Toolchain & Build
- Upgraded Blood toolchain from `0.0.22` to `0.0.28` across `package.blood` (with required `Grant.source: .Blood`), `package.lock` (16 verified dependencies), CI/release workflows, docs, and download site.

### Security
- Replaced query-string media auth (`?h=` / `?k=`) with `HttpOnly; SameSite=Strict; Path=/api/media` session cookies (`POST /api/auth/session` and `POST /api/auth/logout`) so secrets never appear in `<img>`, `<video>`, or Download URLs (header auth remains supported for iOS Shortcuts and API clients).
- Added same-host `Origin` verification on state-changing `POST` requests, `Cache-Control: no-store` on HTML responses, and Slowloris protection via `http.Config.read_progress_ms = 15000`.
- Created `.fastshare/` subdirectories and the user config directory with owner-only `0700` permissions; persisted metadata files write atomically with `0600` mode on creation.
- Validated LAN IPv4 addresses strictly (4 numeric octets, rejecting `0.*`, `127.*`, `169.254.*`, and preferring RFC 1918 subnets) and used rejection sampling in `random_pin()` to eliminate modulo bias.
- Added `NoFollow` symlink protection and a 16 MB image fallback cap on `GET /api/media/{id}/thumb` (videos without a cached thumbnail now return `404` instead of reading full video bytes).
- Eliminated all `sh -c` shell interpolation and predictable `/tmp` files in `open_folder`, `move_to_trash`, `detect_lan_ip`, and `pick_folder_native` by invoking OS binaries directly with `argv` and capturing stdout.
- Hardened `is_safe_folder_path`, added `is_safe_single_filename`, and validated `--dir` / `--port` CLI arguments with clear stderr warnings.
- Sanitized `Content-Disposition` filenames against header-breaking characters (`"`, `;`, `\r`, `\n`, `/`, `\`).
- Added one-time pairing token delivery (clears `issued_token` from server memory immediately after claim) and fail-closed RNG checks on approve and QR rotate routes.
- Added `Content-Security-Policy` and `X-Frame-Options: DENY` headers on the embedded app and landing site (`site/vercel.json`).
- Expanded `.gitignore` for common credential/editor patterns and added CI `gitleaks` secret scanning, `make build-headless` CI gating, Dependabot for GitHub Actions, `.sha256` release checksum files, and `node --check` validation across all embedded JS blocks (`src/web_page.blood` and `site/index.html`).

### Performance
- Removed byte-by-byte upload/thumbnail copy loops and double atomic `.part` writes by calling zero-copy `std.sys.Fs.write_durable` (uploads) and `std.sys.Fs.write_atomic` (thumbnails) directly on borrowed request bytes.
- Added an in-memory `thumb_ids` set (zero per-poll `stat` syscalls), merged double mutex locks on ETag checks, serialized `save_index` / `hidden.txt` writes outside the main state mutex with revision ordering, and switched JSON response encoding to direct span-buffered `push_escaped` / `push_quoted` writers.
- Fixed persisted `created_at_ms` / `last_seen_ms` timestamps to use `std.sys.Clock.wall()` while keeping `Clock.now()` for in-memory pairing TTLs.
- Added HTTP `Range` (`206 Partial Content`), `Accept-Ranges: bytes`, `HEAD`, and `ETag` / `If-None-Match` (`304 Not Modified`) support for media downloads, thumbnails, and state polling.
- Moved `POST /api/media/{id}/thumb` disk writes outside the global mutex and fixed a parallel upload filename overwrite race using `in_flight_names` reservation plus Phase-3 SHA-256 re-check.
- Optimized `scan_existing_media` with O(1) name/hash/hidden sets and a 32-byte magic-byte prefix read before loading full files into RAM.
- Switched `view_by_date` / `view_by_device_type` to O(N) `Map` grouping with deterministic sorting (descending dates, ascending device/type labels).
- Fixed browser blob URL memory leaks by caching only tiny 320px JPEG thumbnails and revoking unused object URLs.
- Replaced eager gallery `<video>` fetches with lightweight poster thumbnails and lazy lightbox playback, switched multi-select toggles to in-place DOM updates, and parallelized batch hide/delete actions.

### UI & UX
- Loaded cached video poster thumbnails on PC and reloaded phones via `has_thumb` (no more grey fallback boxes for uploaded videos).
- Added a compact Gallery Stats Strip (`photos · videos · total size`), tile hover/focus metadata scrim, byte-weighted upload speed & ETA telemetry, lightbox `1× / 2×` zoom (`Click` / `Z`), PC **Copy Image** button, and lightbox keyboard hint footer.
- Added keyboard-accessible gallery tiles (`role="button"`, `tabindex="0"`, `Enter`/`Space`), `Escape` clearing the focused search bar, and alphabetical `By Device` group ordering.
- Redesigned the native Blood desktop window (`src/ui_app.blood`) with the monochrome **Orca dark** palette, left sidebar rail, live status/storage summary card, and color-coded `Photo`/`Video` & `Copy`/`Move` pills.
- Added gallery search, `All / Photos / Videos` filter, active device filter chip, `Select All / Clear All`, `Open Folder` button on PC, mobile `Disconnect` button, touch swipe navigation in the lightbox, Enter-key form submit, video play overlay, HEIC non-Safari lightbox hint, broken-image fallback, and PWA manifest/icon (`/manifest.webmanifest`, `/icon.svg`).
- Removed `user-scalable=no` from viewport meta and added `:focus-visible`, ARIA attributes, and `prefers-reduced-motion` support.
- Updated landing site (`site/index.html`) interactive preview tabs to actually regroup tiles by **Order**, **Date**, and **Device**, added `noreferrer` on footer links, noted SHA-256 release verification, and added OpenGraph/Twitter meta tags.

### Fixes
- Replaced limited 9-escape `decode_pct_simple` with full RFC 3986 `percent_decode` for Unicode filenames.
- Added FreeDesktop `.trashinfo` metadata writing to the pure XDG Trash fallback and preserved `XDG_CONFIG_HOME` when resolving `folder.txt`.
- Removed stale hashes from `hidden.txt` when a previously hidden file is explicitly re-uploaded, and hardened `startPhonePair` polling against transient Wi-Fi blips (matching the 5-minute TTL).
- Fixed XDG Trash fallback collisions so identically named files moved to Trash don't overwrite each other.
- Fixed native `ui_app.blood` pending banner filtering, redundant tab-switch disk reads, and raw media kind labels.
- Accepted optional validated port argument in `scripts/setup-firewall.sh`.

## [0.1.0] - 2026-12-25
- Initial public release of FastShare (Home Wi-Fi only, Blood `0.0.22`, Orca dark UI, QR + PIN + Approve pairing, cached thumbnails, Remove from App & Move to Trash, Vercel download site, multi-OS CI releases).
