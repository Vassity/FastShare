# iOS Shortcut Auto-Sync Setup (No Mac Required)

Because Apple stops background apps from syncing continuously on iPhone, **iOS Shortcuts Automation ("Run Immediately")** is the most reliable, Mac-free way to get automatic photo syncing to your PC over **Home Wi-Fi**.

> **Important:** Make sure your iPhone is already paired with FastShare on your PC and you have your device key from pairing.

---

## Option 1: Copy & Keep Both (Recommended Safe Default)

### Create the Shortcut (`Send to FastShare`)
1. Open the **Shortcuts** app on your iPhone and tap **`+`**.
2. Name it **`Send to FastShare`**.
3. Add Action: **Get Current Wi-Fi Network** → **Network Details**.
4. Add Action: **If** `Network Name` `is` *(your Home Wi-Fi name)*:
   - Add Action: **Find Photos** → Filter: **Date Taken** `is in the last` `24 hours`.
   - Add Action: **Repeat with Each** `Photos`:
     - Add Action: **Get Contents of URL**
       - **URL:** `http://<YOUR-PC-IP>:3847/api/media`
       - **Method:** `POST`
       - **Headers:**
         - `X-FastShare-Key`: *(your paired device key)*
         - `X-Filename`: `Repeat Item` → *Name*
         - `X-Transfer-Mode`: `copy`
       - **Request Body:** `File` → `Repeat Item`
   - **End Repeat**
5. **End If**.

*(FastShare automatically skips duplicates using SHA-256, so running this multiple times never creates duplicate copies on your PC!)*

### Turn On Automatic Triggers ("Run Immediately")
Go to **Shortcuts → Automation → `+`**:
- **Trigger A — When Camera Closes:**
  - Choose **App → Camera → Is Closed → Run Immediately** → Run **`Send to FastShare`**.
- **Trigger B — When Joining Home Wi-Fi:**
  - Choose **Wi-Fi → Your Home Wi-Fi → Is Connected → Run Immediately** → Run **`Send to FastShare`**.
- *(Optional)* Turn off **Notify When Run** so it runs quietly in the background.

---

## Option 2: Move & Free Up Space (Copy First, Then Delete on Phone)

> **Safety Rule:** Only delete on your iPhone **after** FastShare confirms `"verified": true`.

Inside the **Repeat with Each** loop above:
1. Change header `X-Transfer-Mode` to `move`.
2. Add Action: **Get Dictionary Value** for key `verified` in `Contents of URL`.
3. Add Action: **If** `Dictionary Value` `is` `true`:
   - Add Action: **Delete Photos** (`Repeat Item`). *(iOS displays Apple's built-in confirmation sheet once for safety.)*
4. **End If**.

*(Safari / browser mode always stays **Copy & Keep Both**, because Apple does not allow web pages to delete photos from your iPhone library.)*
