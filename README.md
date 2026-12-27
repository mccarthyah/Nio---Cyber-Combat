# NIO: Cyber Combat

A cyber-soldier progression game built with **Godot 4.8** (GDScript, 2D,
GL Compatibility), ready for **Web export**.

One soldier, five evolutions:

| # | Stage | Genre | Weapon / vehicle |
|---|---|---|---|
| 1 | Fists | Platformer | Punch (J) + kick (K) |
| 2 | Sword | Platformer | Slash (J), heavy slash (K), dash (L) |
| 3 | Operatives | Top-down twin-stick shooter | Overhead humans, rapid blaster |
| 4 | Tank | Top-down twin-stick shooter | Heavy tank, heavy shells |
| 5 | Space Battle | Space shooter | Starship, twin blasters |

Clearing a stage unlocks the next. Progress + best scores save locally.
See [docs/CONTROLS.md](docs/CONTROLS.md) and [docs/EXPORT_WEB.md](docs/EXPORT_WEB.md).

## Run it
1. Open this folder in **Godot 4.8-stable** (Import → select `project.godot`).
2. Press **F5** (run main scene) or **F6** (run current stage scene).
3. Or export Web: `./tools/export_web.sh`, then serve `build/web/`.

## Layout
- `project.godot`, `export_presets.cfg` (Web preset → `build/web/index.html`)
- `scenes/` — Main menu, Stage1–5, Player/Enemy/Bullet/HUD scenes
  (scenes are minimal roots; levels are built in code for reliability)
- `scripts/` — `GameState` (autoload save/progression), `InputManager`
  (optional gamepad input), `StageBase`, `Background` (layered parallax
  scenery), `PlayerPlatformer` (fists/sword), `PlayerTwinStick` (operative/tank),
  `PlayerShip`, `TouchControls` (multi-touch sticks/buttons), `Enemy`,
  `OverheadActor` (animated overhead people), `PlatformActor` (side-view operatives
  and articulated combat poses), `TankArt` (shared vehicle artwork),
  `Bullet`, `Pickup`, `HitEffect`, `HUD`, `Main`
- `docs/`, `tools/export_web.sh`

## Google Drive
Project ZIP + Web build ZIP are uploaded to the Drive folder
*NIO Cyber Combat - Godot 4.8 Web*. Download the web ZIP, unzip, and
serve it over http(s) to play in the browser (Drive preview can't run it).
