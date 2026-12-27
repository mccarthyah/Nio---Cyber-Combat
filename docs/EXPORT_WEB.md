# Web export (Godot 4.8)

## Status: exported ✅
The Web build was exported with **Godot 4.8-stable** (`4.8.stable.official`)
using the Drive binary `Godot_v4.8-stable_linux.x86_64.zip` and the
`web_nothreads_release` template. Output is in `build/web/`
(`index.html`, `index.wasm`, `index.pck`, …) and the zipped build
`NIO-Cyber-Combat-Godot48-WebBuild.zip` is in the Drive folder
*NIO Cyber Combat - Godot 4.8 Web*.

All 6 scenes (Main + Stage1–5) were run headless with zero script errors
before exporting. Touch, multi-touch gameplay, optional double jump,
melee-only Stage 2 enemies, top-down arena behavior, pickups, hit effects,
and jump-height regression tests also passed.

## Polish pass
- Optional gamepad support with analog movement/aim, face buttons, bumpers,
  triggers, D-pad, and Start; keyboard/mouse/touch remain available.
- Platform jump buffering and coyote time make taps more forgiving.
- Each stage and the main menu use procedural layered/parallax scenery.
- Defeated enemies can drop repair/data pickups; hits have flashes, bursts,
  and bullet trails without changing stage order or objectives.
- Space enemies stay inside the arena and use proximity damage so they cannot
  pin the player; melee attacks have visible punch/kick/sword animation, and
  player and enemy tanks share detailed procedural vehicle artwork.
- Stage 3 uses animated overhead human operatives with independent weapon aim.
  Enemy tanks fire heavy shells at the player and use angular twin-cannon turrets
  instead of the former locking-ring visual.
- Stages 1–2 use the same layered operative art language in side view, with
  animated limbs for the player and enemies. The fists heavy attack is an
  articulated knee-and-boot kick rather than a single-line strike.

## What is set up
- `export_presets.cfg` — preset **Web**, output `build/web/index.html`,
  `variant/thread_support=false` so the build runs on plain static hosting
  (GitHub Pages, Netlify, any `http.server`) **without**
  COOP/COEP cross-origin-isolation headers.
- `project.godot` — `config/features=PackedStringArray("4.8", "GL Compatibility")`,
  viewport 1152×648, stretch `canvas_items` / `expand`.

## Re-export steps
1. Install **Godot 4.8-stable** (editor) + export templates
   (`Godot_v4.8-stable_export_templates.tpz`, Editor → Manage Export
   Templates → *Install from file*).
   - Note: the full templates file (1.35 GB) exceeds the 100 MB Drive
     transfer limit, so it could not be staged directly. The web-only
     template (`web_nothreads_release.zip`, ~9 MB) was reconstructed from
     the engine files in `godot_4.8_web_export_nothreads_release.zip`
     (Drive) and placed at
     `~/.local/share/godot/export_templates/4.8.stable/`.
     For future exports, install the full `.tpz` via the editor instead.
2. Run headless:
   ```bash
   chmod +x tools/export_web.sh
   ./tools/export_web.sh
   ```
3. Serve + play:
   ```bash
   python3 -m http.server 8000 --directory build/web
   # open http://localhost:8000
   ```

## Google Drive
- Folder *NIO Cyber Combat - Godot 4.8 Web* contains the project ZIP,
  the Web build ZIP, and this doc.
- Note: Drive's built-in preview cannot run a Godot web game directly —
  download the web ZIP, unzip, and serve the folder (or host it on
  GitHub Pages / Netlify / itch.io). The project ZIP opens in Godot 4.8.

## Troubleshooting
- Black screen on web: check the browser console; ensure you served over
  `http://`/`https://` (not `file://`).
- Templates mismatch: templates must be **4.8-stable**, same as the editor.
- Input not working: click the canvas once so it has focus
  (`html/focus_canvas_on_start=true` is already set).
