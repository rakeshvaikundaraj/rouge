# Phase 1 — Scope & Working Rules (agent briefing)

**Derived from:** [`docs/DESIGN.md`](DESIGN.md) (Project 1 — Top-Down Roguelite, v2)
**Status:** Reading notes / scope lock for Phase 1. `DESIGN.md` remains authoritative — if this file and `DESIGN.md` ever disagree, `DESIGN.md` wins.
**Purpose:** A single-page restatement of §1b (working rules) and §13.1 + §12b + §13b (what Phase 1 does and does not contain), so the phase boundary is unambiguous before any code is written.

---

## 1. Agent Working Rules (§1b) — restated

### Process discipline
1. **One phase at a time.** At the end of a phase, stop and report four things: what was built, how to test it, known issues, and assumptions made. Do not begin the next phase until told to.
2. **No invented features.** Anything not in `DESIGN.md` is either asked about first or listed as a *suggestion* in the report — never silently added.

### Code conventions
3. **Full static typing** in GDScript — typed variables, typed function signatures, typed arrays.
4. **No magic numbers in code.** Gameplay values live in data resources or a central `constants.gd`.
5. **Signals, not node walks.** Cross-system communication goes through `EventBus`; no brittle lookups like `get_node("../../X")`.
6. **Small, single-purpose scripts** — roughly 300 lines maximum; split into components beyond that.

### Robustness
7. **Placeholder art must always work.** No feature may depend on final sprites existing.
8. **One seeded RNG.** All randomness (rewards, spawns, zone order, drops) flows through a single `RunRNG` autoload seeded at run start, with the seed shown in the debug overlay so bugs are reproducible.
9. **`save_version` key in every save.** A missing, older, or corrupted save must fall back to defaults and never crash.

### Housekeeping
10. **Git discipline:** standard Godot `.gitignore` (at minimum `.godot/` and export artifacts); commit at the end of each phase and at each meaningful step, with clear messages.
11. **Maintain `docs/CHANGELOG.md` and `docs/TESTING.md`** — the latter a short manual test checklist per phase — updated every phase.
12. **Debug tools are debug-build only**, gated behind `OS.is_debug_build()` so they cannot ship in a release export.

---

## 2. Phase 1 includes

### 2a. Prerequisite — project settings (§3, "configure before Phase 1")
- Viewport **480 × 270**, window override **1920 × 1080**
- Stretch: `canvas_items` / `keep` / `integer`
- Default Texture Filter: **Nearest**
- One shared **16 × 16** TileSet
- Camera2D: zoom 1, pixel-snapped, minimal smoothing
- Full input map: `move_up`, `move_down`, `move_left`, `move_right`, `shoot`, `reload`, `dash`, `skill`, `interact`, `pause`

### 2b. Core build (§13.1 — "Core feel, one test room")
- `player.gd`: 8-directional/analog movement, snappy start/stop, fixed base speed, HP, damage intake, death → `RunManager.end_run(false)`
- **Aim**, isolated in one function so mouse aim can later be swapped for controller-stick aim
- `player_dash.gd`: short burst (~0.15–0.2 s) in move direction, or aim direction when idle; i-frames for the dash duration plus a small buffer; fixed cooldown (~0.8 s); no resource cost
- **One hardcoded pistol** with shooting, magazine, and reload:
  - infinite reserve, reload always refills to `mag_size`, no reserve counter anywhere
  - shooting blocked during reload; auto-reload when the mag hits 0 and the player tries to shoot
  - dash does **not** cancel a reload; reload progress continues while dashing
- **One enemy:** `chaser` only
- **HUD:** ammo and HP only
- **One test room** (not a zone system)

### 2c. Game Feel Tier A (§12b — explicitly "do not postpone")
1. **Input buffering** (~0.1 s) for `dash`, `reload`, `shoot`, implemented as one reusable `InputBuffer` helper (store press timestamp per action; consume when the action becomes available)
2. **Hit flash** — shared canvas-item shader with a `flash_amount` uniform, ~0.05 s white flash on damage, used by both enemies and the player
3. **Hitstop** — 30–50 ms of heavily reduced `Engine.time_scale` (or paused physics step) on a kill/heavy hit, guarded against overlapping calls so time scale never stacks or sticks
4. **Post-hit invulnerability** (~0.5 s) with sprite blink, sharing the i-frame flag with dash
5. **Spawn warning** — enemies appear after a ~0.5 s marker, cannot attack during a short spawn grace period, and never spawn within a minimum distance of the player

### 2d. Debug tools — started in Phase 1 (§13b)
- `F1` overlay, debug builds only
- Cheats: god mode, refill ammo, kill all enemies, skip current zone, jump to next floor
- Spawn enemy by id; give part by id; give/switch weapon by id
- Time-scale slider (0.1x–2x)
- Overlay readouts: FPS, run seed, current floor/zone, equipped weapon's computed stats, enemy count
- Godot's built-in "Visible Collision Shapes" for hitbox verification

### 2e. Phase completion requirements
- **Acceptance criterion 1 (§13b):** move, aim, shoot, reload, and dash in a test room; kill a chaser; die and restart; **no dropped inputs**; stable 60 FPS
- End-of-phase report (what was built / how to test / known issues / assumptions)
- A commit with a clear message
- `docs/CHANGELOG.md` and `docs/TESTING.md` updated

---

## 3. Phase 1 excludes

| Excluded from Phase 1 | Lands in |
|---|---|
| Data-driven weapons: `WeaponData`, `WeaponPart`, `WeaponInstance`, stat computation, `PartInventory` | Phase 2 |
| The other three base guns (SMG, Shotgun, Rifle) and their default parts | Phase 2 |
| Active skills: `ActiveSkillData`, `player_skill.gd`, the 4 skills, per-weapon cooldown tracking | Phase 3 |
| Remaining enemy behaviors (shooter, lobber, charger, splitter) and `telegraph.gd` | Phase 4 |
| Zones: `zone_base`, combat zone with locked doors and spawn tables, portals | Phase 5 |
| Reward + Workbench systems and UI, relief zone, reward zone, part pool (~3 per slot per gun + signature parts) | Phase 6 |
| Floors: `floor_generator`, `FloorData`, zone selection, boss zone, one boss, difficulty scaling | Phase 7 |
| `GameManager` meta-progression, unlock pool, run summary screen, save/load | Phase 8 |
| Weapon visuals: `WeaponAssembler` with stacked part sprites — placeholder rectangles only | Phase 9 |
| Audio: sound hooks via `EventBus`, chiptune integration | Phase 10 |
| Game Feel **Tier B**: weapon-weighted screen shake, gun recoil kick, wall sliding/corner correction, pickup magnet, low-ammo/reload feedback | Phases 2–5, as related systems appear |
| Game Feel **Tier C**: camera look-ahead, audio pitch variation, auto-pause on focus loss, remember last-equipped parts | Polish phase |
| QoL pass: damage numbers, enemy health bars, off-screen indicators, colorblind-safe telegraphs, full pause, seed display, death recap, shake/flash sliders, auto-save between zones | Phase 11 |
| The full vertical slice (2 guns, ~10 parts, 3 enemy types, 1 boss, death-restart loop, Workbench + Reward) | Spread across Phases 1–7 — **not** all at once in Phase 1 |
| Any content listed as an open decision in §14 (part counts/stat values/rarity curve, final skills, floors per run, pickup-vs-reward weapons, controller aim, boss designs) | Deferred by design |

---

## 4. Open conflicts to settle before coding

Recorded per Rule 2 ("ask first, or list as a suggestion"):

1. **"One hardcoded pistol" vs. Rule 4 (no hard-coded numbers).**
   §13.1 says *hardcoded* pistol; §1b.4 says no hard-coded gameplay numbers.
   *Proposed assumption:* pistol **identity** is hardcoded, but its numbers still live in `constants.gd`, so Phase 2 becomes a rename/migration rather than a rewrite.

2. **Telegraphs in Phase 1.**
   §9 makes a telegraph mandatory for every damaging action, but `telegraph.gd` is scoped to Phase 4 and Phase 1 contains only a chaser.
   *Proposed assumption:* give the Phase 1 chaser a minimal inline telegraph, then refactor it into `telegraph.gd` in Phase 4.

3. **Script split.**
   Phase 1 describes "`player.gd`, movement, aim, dash", while §4's tree has `player_dash.gd` and `player_weapon.gd` as separate files.
   *Proposed assumption:* split now to respect the ~300-line rule (§1b.6).

---

## 5. One-line summary

Phase 1 = **project settings + a typed, signal-decoupled player (move/aim/dash/HP) + one hardcoded pistol (shoot/mag/reload) + one chaser + ammo/HP HUD + Game Feel Tier A + the F1 debug toolset**, in a single test room, proven by acceptance criterion 1 at a stable 60 FPS — and nothing from the weapon-data, skill, zone, reward, floor, meta, art, or audio layers.
