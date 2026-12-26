# Web export (Godot 4.8)

## What is set up
- `export_presets.cfg` — preset **Web**, output `build/web/index.html`,
  `variant/thread_support=false` so the build runs on plain static hosting
  (GitHub Pages, Netlify, Google Drive preview after unzip, any `http.server`)
  **without** COOP/COEP cross-origin-isolation headers.
- `project.godot` — `config/features=PackedStringArray("4.8", "GL Compatibility")`,
  viewport 1152×648, stretch `canvas_items` / `expand`.

## Export steps (local machine)
1. Install **Godot 4.8-stable** (editor) from the `4.8-stable` GitHub release.
2. Install export templates: Editor → Manage Export Templates →
   *Install from file* → `Godot_v4.8-stable_export_templates.tpz`.
3. Open this project, or run headless:
   ```bash
   chmod +x tools/export_web.sh
   ./tools/export_web.sh
   ```
4. Serve + play:
   ```bash
   python3 -m http.server 8000 --directory build/web
   # open http://localhost:8000
   ```

## Google Drive
- Upload the **project ZIP** (source) and the **web build ZIP**
  (`build/web/` zipped, containing `index.html` + `index.js`/`index.wasm`/etc.)
  to the Drive folder *NIO Cyber Combat - Godot 4.8 Web*.
- Note: Drive's built-in preview cannot run a Godot web game directly —
  download the web ZIP, unzip, and serve the folder (or host it on
  GitHub Pages / Netlify / itch.io). The project ZIP opens in Godot 4.8.

## Troubleshooting
- Black screen on web: check the browser console; ensure you served over
  `http://`/`https://` (not `file://`).
- Templates mismatch: templates must be **4.8-stable**, same as the editor.
- Input not working: click the canvas once so it has focus
  (`html/focus_canvas_on_start=true` is already set).
