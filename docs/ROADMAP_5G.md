# Roadmap: 5G & Away-from-Home Sync (v2)

In **v1**, FastShare intentionally runs **Home Wi-Fi only** because:
- The [Blood programming language](https://github.com/anomalyco/blood) is currently **pre-alpha** and its networking/TLS stack is unaudited.
- Home Wi-Fi keeps your photos fast, private, and completely off the public internet.

## Planned for v2
- **Encrypted remote sync over 5G** by routing FastShare through an audited end-to-end encrypted tunnel (such as **Tailscale** or **WireGuard**) — still zero third-party cloud storage of your photos.
- **Native mobile companion app** (optional) for direct album browsing while open and tighter background scheduling where supported by iOS/Android.
- **Live PC QR code graphics** rendered directly inside the Blood desktop window.
- **HEIC → JPEG preview thumbnails** on Linux/Windows PCs while keeping untouched original `.HEIC` files on disk.
