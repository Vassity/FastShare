# Permissions Audit

FastShare is designed around **zero persistent browser permissions** — you explicitly pick only the files or folders you want to send.

| Mode | Device | OS Permissions Requested | Camera / Mic / Contacts / Location? |
| --- | --- | --- | --- |
| **Web UI (QR link)** | iPhone (Safari), iPad, Android (Chrome), PC | **None (zero persistent permissions).** Uses the OS built-in file picker (photos, videos, audio, and documents you select). | **No — never.** |
| **iOS Shortcut (v1)** | iPhone / iPad | **Photos only** (plus standard Home Wi-Fi name check if you add the Wi-Fi guard). | **No — never.** |
| **Future Native App (Phase 2)** | iPhone | `NSPhotoLibraryUsageDescription` (supports *Limited Selected Photos*) + mandatory iOS 14+ `NSLocalNetworkUsageDescription` (required by Apple to reach your PC on Home Wi-Fi). | **No — never.** |
| **Future Native App (Phase 2)** | Android | `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` (`READ_MEDIA_VISUAL_USER_SELECTED` on Android 14+). | **No — never.** |
