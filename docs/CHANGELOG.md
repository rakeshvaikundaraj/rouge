# Changelog

All phase-level changes. Newest first. Per DESIGN 1b.11 this file is updated every phase.

## Phase 1 — Core feel, one test room (2026-12-13)

Scope per DESIGN 13.1 + 12b Tier A + 13b (debug tools).

### Added
- **Project settings** (DESIGN 3): 480x270 viewport at 1920x1080 override, `canvas_items` / `keep` / `integer` stretch, nearest-neighbour texture filter, 2D pixel snapping, full input map (`move_*`, `shoot`, `reload`, `dash`, `skill`, `interact`, `pause`).
- **Autoloads:** `EventBus` (all DESIGN 5 signals declared), `RunRNG` (single seeded RNG, seed shown in overlay), `RunManager` (run state + `god_mode` + restart loop), `DebugTools` (debug-build-only F1 overlay).
- **`constants.gd`** (`GameConstants`): every Phase 1 gameplay number. `PISTOL` and `CHASER` dictionaries use the exact `WeaponData` / `EnemyData` field names for the Phase 2 migration.
- **Player** (`entities/player/`): 8-directional movement, isolated mouse aim function, HP + damage, death -> `RunManager.end_run(false)`.
- **`player_dash.gd`:** burst dash, fixed cooldown, i-frame window + buffer, no back-reference to the player.
- **`player_weapon.gd`:** data-driven pistol, magazine, reload (dash does not cancel it), auto-reload on empty trigger pull, infinite reserve.
- **`projectile_base.tscn/.gd`:** simple player projectile.
- **Enemy:** `enemy_base.gd` state machine (idle -> telegraph -> attack -> recover), `chaser.gd` (inherited scene), `enemy_base.tscn`.
- **Game Feel Tier A:** `InputBuffer` (0.1 s), hit flash shader + `HitFlash` component, `Hitstop` (guarded, restores prior time scale), post-hit i-frames with blink, spawn warning + grace.
- **HUD:** HP, ammo, reload indicator.
- **Test room** (`main/main.tscn`): walls, two cover blocks, one chaser, containers, fixed camera.
- **Debug tools:** F1 overlay (FPS, seed, floor/zone, enemy count, pistol stats, player stats, god/time scale), F2 god mode, F3 refill ammo, F4 kill all, F5 spawn chaser, time-scale slider. `skip_current_zone`, `jump_to_next_floor`, `give_part`, `switch_weapon` are explicit stubs until their phases.

### Verification
- Godot 4.6.1: editor import clean, main scene run clean (1500 frames, no script errors).
- Temporary headless smoke harness (deleted afterwards) exercised 29 assertions, all passing: run/seed state, pistol stats from data, firing + ammo drain, semi-auto re-press requirement, projectile spawn, reload lifecycle, enemy damage/events/death, player damage + i-frames + god mode, HUD text, debug spawn/toggles/time scale/stubs, and the full spawn-warning -> chase -> telegraph -> damage loop.
- Not machine-verifiable: visual hit flash, pixel snapping, 4x integer scaling. See `TESTING.md`.

### Deviations / decisions
- Phase 1 has no zone, so the camera is fixed at the room center instead of following the player; the room equals the viewport.
- `RunManager` carries a `god_mode` flag rather than DebugTools reading gameplay state, so gameplay code never depends on the debug autoload.
- Death restarts the scene directly; the run-summary hand-off is Phase 8.
- `chaser.tscn` is an inherited scene of `enemy_base.tscn` so structure stays in one place.
- `attack_range` / `recover_time` / `attack_pause` are not `EnemyData` fields; they live in `GameConstants` as `CHASER_*` until Phase 4 adds behavior data.
- Enemies and the player do not physically collide (separate physics layers); the chaser stops at its attack range.

### Fixed
- **Bullets passed through walls.** `projectile_base.tscn` set `monitorable = false`; with that flag the Area2D never reported its own `body_entered` overlaps in Godot 4.6.1, so projectiles flew through the world. Removed the flag. Verified headlessly on all four outer walls, both cover blocks, enemy damage, and the real weapon-firing path (12/12 checks).

