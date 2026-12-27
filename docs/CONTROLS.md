# Controls & stage guide

## Keyboard and mouse

| Action | Key |
|---|---|
| Move | A / D (platformer) · WASD / arrows (twin-stick, space) |
| Jump | Space |
| Double jump (optional) | Press Space again in midair; enable/disable in the main menu |
| Punch / Sword slash / Fire | J or Left mouse button |
| Kick / Heavy slash | K |
| Dash / Boost | L or Shift |
| Aim | Mouse (twin-stick and space stages) |
| Pause | P or Esc, or the HUD **II** button |

## Gamepad

Gamepad support is optional and works alongside keyboard, mouse, and touch.
The first connected controller is used; analog sticks have a radial deadzone
and rescaled travel for smooth movement.

| Action | Gamepad control |
|---|---|
| Move / drive / thrust | Left stick or D-pad |
| Jump / double jump | **A** (press again in midair) |
| Punch / Sword slash | **X** (hold to repeat) |
| Kick / Heavy slash | **Y** (hold to repeat) |
| Dash / Boost | **Left bumper** (LB) |
| Aim + fire (stages 3–5) | Right stick; **right bumper (RB)** or right trigger fires |
| Pause | **Start** |

Platform jumps include a short jump buffer and coyote time, so a tap just
before landing or just after leaving a ledge is not lost. Punches and kicks
have visible extensions; sword attacks pivot through a bright swing arc.

## Touch controls

Touch controls are available in every stage. On the Web build they are shown
by default; use the HUD **TOUCH** button to hide or show them. On native
touch devices they appear automatically, and the first screen touch also
enables them. Landscape orientation is recommended for the two-stick stages.

| Touch control | Action |
|---|---|
| Left **MOVE** stick | Move (platformer), drive/thrust (stages 3–5) |
| **JUMP** / **JUMP x2** button | Jump; tap again in midair for double jump (stages 1–2) |
| **PUNCH** / **SLASH** button | Light attack; hold for repeated attacks |
| **KICK** / **HEAVY** button | Heavy attack |
| **DASH** button | Dash (stage 2, operatives, tank) |
| Right **AIM + FIRE** stick | Aim and fire continuously (stages 3–5) |
| **BOOST** button | Boost thrust (stage 5) |
| HUD **II** button | Pause; overlay buttons work with touch |

The two sticks support simultaneous multi-touch. Release a stick to stop its
action. Quick taps are queued so they are not lost between physics frames.
Double jump is enabled by default and can be toggled in the main menu; the
setting is saved with progress. Stage 2 uses only melee walkers and chasers.

## Pickups and feedback

Defeated enemies can leave a green **repair** pickup (restores 2 HP) or a gold
**data** pickup (awards 150 points). Pickups are optional rewards; they do not
change enemy counts, stage goals, or the five-stage progression. Hits also
produce a short procedural burst and enemy flashes for clearer combat feedback.

## Progression
1. **Stage 1 — Fists platformer.** Punch and kick the guards, reach the green gate.
2. **Stage 2 — Sword platformer.** Slash, heavy slash, and dash through tougher guards.
3. **Stage 3 — Top-down operative twin-stick.** Move like an overhead runner in any direction and aim with the sticks. Destroy all hostile operatives.
4. **Stage 4 — Top-down tank twin-stick.** Slow movement, heavy shells, high HP. Break the armour column.
5. **Stage 5 — Space battle.** Thrust, aim, boost, and twin blasters. Destroy every ship and asteroid; asteroids bounce inside the arena so they remain reachable.

Clearing a stage unlocks the next one and saves progress
(`user://nio_cyber_combat_save.cfg`). The main menu shows best scores.
