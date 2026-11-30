# Local web operation

Current client: Flutter web with Bridge 0.15.4. Desktop source is archived under
`legacy/desktop` and is not part of the production UI. The current workflow is
local development/testing; no public site or hosting destination is configured.

```powershell
flutter pub get
python tools/package_addon.py
flutter build web --no-web-resources-cdn --no-wasm-dry-run
python -m http.server 8085 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:8085`. Keep the server process running. Do not open
`index.html` through `file://`. After rebuilding, use Ctrl+Shift+R in the browser.
The final command binds only to loopback and does not expose the app to the LAN.

Draft storage is browser- and origin-specific: `localhost` and `127.0.0.1`, or two
different ports, have separate drafts. Download JSON before changing browsers,
addresses or clearing site data. Only the active draft is included in a JSON file.
Clipboard permission may vary; the export dialog also provides selectable text.

The browser does not scan WoW files, install/update addons or upload profiles.
Download the bundled addon and install it manually. File-list changes or first
installation require a full game restart; ordinary addon content updates can use
`/reload`. The user guide always recommends a restart for a predictable first trial.

Future static hosting is technically possible, but is outside the current trial.
Accounts, cloud sync, share links and third-party addon configuration adapters are
not implemented. See [local trial](LOCAL_TRIAL.tr.md).
