# Top-Down Roguelite (Project 1) — Structure & Build Instructions (v2)

**Engine:** Godot 4, GDScript
**Audience:** opencode (AI coding agent). Build phase by phase in the order given in section 13. Do not skip ahead.
**Scope:** Personal/portfolio project, not for release. Gameplay-first. Art is placeholder until the real pixel art exists (see section 2).

Values marked **[DEFAULT]** are starting numbers or choices to be tuned by playtesting. Do not treat them as final design decisions. Keep them in data resources, never hard-coded in scripts, so they can be changed without touching code.

---

## 1. Design Summary

- **Inspiration:** Honkai: Star Rail's Simulated Universe. The player ascends floor by floor, moving through zones of different types.
- **Zone types:** Combat, Relief/Workbench, Reward, Boss.
- **Perspective:** Top-down, room/arena based, retro pixel-art look.
- **Difficulty target:** Between a bullet-heaven (auto-fire, low-skill defense) and a precision platformer. Achieved with telegraphed enemy attacks, meaningful hit damage, and a skill-expressive dash. No platforming-grade input demands.
- **Controls:** Move, Aim/Shoot, Reload, Dash (i-frames), Active Skill (bound to the equipped weapon).
- **Weapons:**
  - Infinite reserve ammo. Pacing comes from magazine size and reload time.
  - Modular assembly from parts in slots: **Nozzle, Mag, Handle**. A Rifle swaps the Nozzle slot for a **Scope** slot.
  - Each base gun has a **unique signature rare part**.
  - Active skills belong to the weapon, **not** to the character. Swapping weapons swaps the skill.
- **Run structure:** Short runs. Permadeath. Floors ascend in difficulty.
- **Replayability engine:** Part combinations and weapon-skill pairings, varied zone order, and different enemy/terrain mixes per zone.

---

## 1b. Agent Working Rules (read before writing any code)

1. **One phase at a time.** At the end of each phase, stop and report: what was built, how to test it, known issues, and any assumptions made. Do not start the next phase until told to.
2. **Do not add features that are not in this document.** If something seems necessary, ask first, or list it as a suggestion in the report.
3. **Static typing everywhere** in GDScript: typed variables, typed function signatures, typed arrays.
4. **No hard-coded gameplay numbers.** Values live in data resources or a central `constants.gd`.
5. **Decouple with signals.** Use `EventBus` for cross-system communication. Avoid brittle node-path lookups such as `get_node("../../X")`.
6. **Keep scripts small and single-purpose** (about 300 lines maximum; split into components beyond that).
7. **Placeholder art must always work.** No feature may depend on final sprites.
8. **Single seeded RNG.** All randomness (rewards, spawns, zone order, drops) goes through one `RunRNG` autoload with a seed chosen at run start. Show the seed in the debug overlay. This makes bugs reproducible.
9. **Save files carry a `save_version` key.** Loading a missing, older, or corrupted save must never crash; fall back to defaults.
10. **Git discipline.** Add a standard Godot `.gitignore` (at minimum `.godot/` and export artifacts). Commit at the end of each phase and at each meaningful step, with clear messages.
11. **Maintain `docs/CHANGELOG.md` and `docs/TESTING.md`** (a short manual test checklist per phase), updated every phase.
12. **Debug build only tools.** Debug tools (section 13b) must be disabled in release exports via `OS.is_debug_build()`.

---

## 2. Art & Audio Approach

- **Original art by the developer:** player character sprites and modular gun sprites (each part drawn as its own sprite so parts can be composed visually).
- **Original chiptune music** by the developer.
- **Free tilesets** for environments (16x16 packs, e.g. Kenney).
- Until the real art exists, use flat-colored placeholder rectangles/circles. Every entity must work with placeholder art. Never block gameplay work on art.
- Weapon visuals: build the gun sprite at runtime by stacking part sprites at fixed attachment points (see `WeaponAssembler` in section 7).

---

## 3. Project Settings (configure before Phase 1)

- **Base resolution:** 480x270 (16:9). Scales to 1920x1080 at exactly 4x.
- **Tile/sprite size:** 16x16 px. All sprites, tilesets, and collision shapes use this grid.
- **Room playable area:** about 26x14 tiles (416x224 px). Leaves margin for HUD.
- **Project Settings, Display, Window:**
  - Viewport Width/Height: 480 / 270
  - Window Override (test size): 1920 / 1080
  - Stretch Mode: `canvas_items`
  - Stretch Aspect: `keep`
  - Stretch Scale Mode: `integer`
- **Rendering, Textures:** Default Texture Filter = `Nearest`.
- **TileSet:** one shared TileSet resource, tile size 16x16.
- **Camera:** `Camera2D`, zoom 1, pixel-snapped, minimal smoothing.
- **Input map actions:** `move_up`, `move_down`, `move_left`, `move_right`, `shoot`, `reload`, `dash`, `skill`, `interact`, `pause`.

---

## 4. Folder Structure

```
res://
├── autoloads/
│   ├── game_manager.gd        # Meta-progression, save/load (ConfigFile)
│   ├── run_manager.gd         # Current run state
│   ├── run_rng.gd             # Single seeded RNG for the whole run
│   ├── debug_tools.gd         # F1 overlay and cheats (debug builds only)
│   └── event_bus.gd           # Global signals
├── data/
│   ├── weapons/               # WeaponData .tres (one per base gun)
│   ├── parts/                 # WeaponPart .tres (all parts incl. signature parts)
│   ├── skills/                # ActiveSkillData .tres (one per base gun)
│   ├── enemies/               # EnemyData .tres
│   ├── zones/                 # ZoneData .tres (spawn tables, terrain per zone)
│   └── floors/                # FloorData .tres (floor sequence + scaling)
├── entities/
│   ├── player/
│   │   ├── player.tscn / player.gd
│   │   ├── player_dash.gd
│   │   ├── player_weapon.gd       # Shooting, magazine, reload
│   │   └── player_skill.gd        # Runs the equipped weapon's active skill
│   ├── enemies/
│   │   ├── enemy_base.tscn / enemy_base.gd
│   │   ├── chaser.gd, shooter.gd, lobber.gd, charger.gd, splitter.gd
│   │   └── boss_base.gd
│   └── projectiles/
│       └── projectile_base.tscn / projectile_base.gd
├── weapons/
│   ├── weapon_instance.gd         # Runtime assembled weapon (computed stats)
│   ├── weapon_assembler.gd        # Builds WeaponInstance + visual from parts
│   └── part_inventory.gd          # Parts the player owns this run
├── zones/
│   ├── zone_base.tscn / zone_base.gd
│   ├── combat_zone.tscn
│   ├── relief_zone.tscn           # Workbench + healing
│   ├── reward_zone.tscn
│   └── boss_zone.tscn
├── systems/
│   ├── floor_generator.gd         # Builds the zone sequence for a floor
│   ├── zone_selector.gd           # Portal choice between zones
│   ├── reward_system.gd           # Rolls part/reward choices
│   ├── workbench_system.gd        # Part swapping logic
│   ├── telegraph.gd               # Reusable attack-warning component
│   └── portal.gd                  # Leaves a cleared zone
├── ui/
│   ├── hud.tscn                   # HP, ammo/mag, reload, dash CD, skill CD
│   ├── workbench_ui.tscn
│   ├── reward_choice_ui.tscn
│   ├── zone_select_ui.tscn
│   └── run_summary.tscn
└── main/
    ├── main.tscn
    └── run.tscn
```

---

## 5. Autoloads

### `GameManager`
- Persistent meta-progression: unlocked weapons and parts that can appear in runs.
- Save/load to `user://save.cfg` with `ConfigFile`. Use stable string IDs for every weapon, part, and skill (never array indices).
- Starts runs via `RunManager.start_new_run()`.

### `RunManager`
- Current run state: HP/max HP, current floor index, current zone, equipped weapon (`WeaponInstance`), part inventory, run currency, upgrades/boons taken.
- `start_new_run()`: reset state, pick the starting weapon, build floor 1.
- `end_run(success: bool)`: hand off to `run_summary.tscn`, report to `GameManager`.

### `EventBus` signals
`enemy_died`, `player_hit`, `enemy_hit`, `weapon_fired`, `reload_started`, `reload_finished`, `dash_used`, `skill_used`, `zone_cleared`, `part_equipped`, `weapon_changed`, `floor_started`, `floor_cleared`.

---

## 6. Data Resources (Custom Resource classes)

Use `class_name` + `extends Resource`. Create `.tres` instances in the editor.

```gdscript
class_name WeaponData
extends Resource

@export var id: String                       # "pistol", "smg", "shotgun", "rifle"
@export var display_name: String
@export var base_damage: float
@export var base_fire_rate: float            # shots per second
@export var base_mag_size: int
@export var base_reload_time: float
@export var base_spread: float               # degrees
@export var base_projectile_speed: float
@export var pellets_per_shot: int = 1        # shotgun > 1
@export var fire_mode: String = "semi"       # "semi" or "auto"
@export var slots: Array[String] = ["nozzle", "mag", "handle"]  # rifle: ["scope", "mag", "handle"]
@export var default_parts: Array[WeaponPart] # parts equipped at run start
@export var signature_part: WeaponPart       # the unique rare part for this gun
@export var active_skill: ActiveSkillData
@export var sprite_base: Texture2D
```

```gdscript
class_name WeaponPart
extends Resource

@export var id: String
@export var display_name: String
@export var slot: String                     # "nozzle", "mag", "handle", "scope"
@export var rarity: String                   # "common", "uncommon", "rare"
@export var is_signature: bool = false
@export var weapon_id: String = ""           # if set, only fits that base gun
@export var stat_mods: Dictionary = {}       # e.g. {"damage_mult": 1.2, "mag_size_add": 4}
@export var special_effect_id: String = ""   # for signature/rare parts with unique behavior
@export var description: String
@export var sprite: Texture2D
```

```gdscript
class_name ActiveSkillData
extends Resource

@export var id: String
@export var display_name: String
@export var cooldown: float
@export var effect_id: String                # matched in player_skill.gd
@export var icon: Texture2D
```

```gdscript
class_name EnemyData
extends Resource

@export var id: String
@export var max_hp: float
@export var move_speed: float
@export var telegraph_time: float
@export var damage: float
@export var behavior: String                 # "chaser","shooter","lobber","charger","splitter"
```

```gdscript
class_name ZoneData
extends Resource

@export var zone_type: String                # "combat","relief","reward","boss"
@export var enemy_pool: Array[EnemyData]
@export var enemy_count_range: Vector2i
@export var terrain_id: String               # picks tileset/layout variant
@export var difficulty_tier: int
```

```gdscript
class_name FloorData
extends Resource

@export var floor_index: int
@export var zone_sequence_template: Array[String]  # e.g. combat, combat, relief, reward, combat, boss
@export var enemy_hp_mult: float = 1.0
@export var enemy_damage_mult: float = 1.0
@export var boss: EnemyData
```

**Stat key vocabulary for `stat_mods`** (keep a single constant list in `weapon_stats.gd` and use it everywhere): `damage_mult`, `fire_rate_mult`, `mag_size_add`, `reload_time_mult`, `spread_mult`, `projectile_speed_mult`, `pellets_add`, `range_mult`.

---

## 7. Weapon System (core of the game)

### Parts and slots
| Slot | Typical stat influence **[DEFAULT]** |
|---|---|
| Nozzle | damage, spread, projectile speed, range |
| Scope (Rifle only, replaces Nozzle) | spread reduction, range, damage on aimed shots |
| Mag | magazine size, reload time |
| Handle | fire rate, spread stability, aim feel |

### `WeaponInstance` (runtime)
- Built from a `WeaponData` plus a dictionary `{slot: WeaponPart}`.
- Computes final stats: start from base stats, apply each equipped part's `stat_mods` in a fixed order (all `*_add` first, then all `*_mult`).
- Exposes `current_mag`, `mag_size`, `reload_time`, `fire_interval`, `damage`, `spread`, etc.
- Recomputes whenever a part changes (emit `EventBus.part_equipped`).
- A part's `special_effect_id` is handled by a `match` in one place (`weapon_effects.gd`), called from fire/hit hooks. Signature parts rely on this.

### `WeaponAssembler`
- Takes a `WeaponInstance` and builds the gun's visual by placing each part's sprite at fixed attachment offsets on a base gun sprite.
- Missing sprite = draw a placeholder rectangle in the part's slot color.

### `PartInventory`
- Holds all parts the player owns this run (equipped and spare).
- Rules: one part per slot per weapon. A part can only be equipped if `slot` matches an available slot of the weapon, and `weapon_id` is empty or matches.

### Shooting and reload (`player_weapon.gd`)
- Fire per `fire_mode` and `fire_interval` while `current_mag > 0`.
- Infinite reserve: reload always refills to `mag_size`. No reserve counter anywhere.
- `reload` action starts a reload taking `reload_time`; shooting is blocked during it. Auto-reload when the mag hits 0 and the player tries to shoot.
- Dash **[DEFAULT]** does not cancel a reload. Reload progress continues while dashing.
- Emit `EventBus.reload_started` / `reload_finished` for HUD and audio.

### Starting weapons **[DEFAULT]**
Four base guns to start, each with a signature rare part and an active skill:
1. **Pistol**: balanced, semi-auto.
2. **SMG**: high fire rate, low damage, auto.
3. **Shotgun**: multiple pellets, short effective range.
4. **Rifle**: slow, high damage, Scope slot instead of Nozzle.

### Active skills (weapon-bound) **[DEFAULT, placeholders to refine]**
Each base gun has exactly one skill with a cooldown (no mana). `effect_id` values matched in `player_skill.gd`:
- Pistol: quick-draw burst (rapid volley of shots ignoring spread).
- SMG: overclock (temporary fire-rate boost, no reload during it).
- Shotgun: point-blank blast (wide knockback cone).
- Rifle: piercing shot (high-damage beam through all enemies in a line).

Skill input: `skill` action. Skill cooldown is shown on the HUD with the equipped weapon's icon.

---

## 8. Player

### `player.gd`
- 8-directional or analog movement, snappy start/stop, fixed base speed.
- HP, damage intake (respects dash i-frames), death calls `RunManager.end_run(false)`.
- Aim: **mouse aim [DEFAULT]**, with an optional controller-stick mode. Isolate aim reading in one function so it can be swapped.

### `player_dash.gd`
- On `dash`: short burst (about 0.15 to 0.2 s **[DEFAULT]**) in move direction, or aim direction if idle.
- I-frames for the dash duration plus a small buffer.
- Fixed cooldown **[DEFAULT 0.8 s]**. No resource cost.

### `player_skill.gd`
- Reads the equipped weapon's `active_skill`. When the weapon changes, load the new skill and keep cooldown states per weapon so swapping is not an exploit **[DEFAULT]**: cooldown stays with the weapon.

---

## 9. Enemies

### `enemy_base.gd`
- State machine: `idle -> telegraph -> attack -> recover`.
- Mandatory telegraph for every damaging action, using `telegraph.gd`. This is the main difficulty-tuning lever.
- HP and damage scaled by the current `FloorData` multipliers.
- On death: `EventBus.enemy_died`, chance of currency drop, `queue_free`.

### Behaviors (extend `enemy_base.gd`)
- `chaser.gd`: runs at the player, melee after telegraph.
- `shooter.gd`: keeps distance, fires after telegraph.
- `lobber.gd`: slow arcing AoE with a warning circle on the ground.
- `charger.gd`: telegraphed straight-line dash.
- `splitter.gd`: splits into two smaller enemies on death.
- `boss_base.gd`: multi-phase pattern chaining of the above attack types, one boss per floor via `FloorData.boss`.

Terrain variety per zone (`terrain_id`) changes layout/cover, so the same enemies play differently across zones.

---

## 10. Floors and Zones

### `floor_generator.gd`
- For floor N, take `FloorData.zone_sequence_template` and create the ordered list of `ZoneData` instances.
- **[DEFAULT]** Template shape: combat, combat, reward, combat, relief, combat, reward, boss. Randomize some positions within constraints (the boss is always last, a relief always comes before the boss).
- Floor difficulty scales through `FloorData` multipliers.

### `zone_selector.gd` and `portal.gd`
- **[DEFAULT]** After clearing a zone, show 2 portals leading to the next zone options, each labeled with its zone type. When the sequence has one fixed next zone, show a single portal.

### Zone behavior
- **Combat:** doors lock on entry, enemies spawn per `ZoneData`, doors unlock when all are dead, emit `zone_cleared`.
- **Relief/Workbench:** no enemies. Heal a portion of HP **[DEFAULT 30%]** and open the Workbench (below).
- **Reward:** choose 1 of 3 offered rewards (parts, boons, or a weapon). See `reward_system.gd`.
- **Boss:** the floor boss. Clearing it ends the floor and starts the next floor with scaled difficulty.

### `workbench_system.gd`
- Lets the player equip/unequip parts from `PartInventory` onto the current weapon, and swap the whole weapon if they own more than one **[DEFAULT: max 2 weapons carried]**.
- Shows before/after computed stats for any hovered part.

### `reward_system.gd`
- Rolls 3 options weighted by rarity **[DEFAULT: common 70 / uncommon 25 / rare 5, rising slightly with floor index]**.
- A base gun's signature part only enters the pool after that gun has been used this run **[DEFAULT]**.
- No duplicate options in one roll.

---

## 11. Meta-Progression (light)

- `GameManager` stores unlocked base guns and parts for the reward pool, plus best floor reached.
- A shallow unlock set (5 to 10 items) is enough. No grind layer.

---

## 12. HUD

HP, current magazine count / mag size, reload indicator, dash cooldown, active skill icon + cooldown, current weapon name, floor number, run currency.

---

## 12b. Game Feel (cheap features, high payoff)

Each item is small (roughly an hour or less). Implement them as small, isolated components so they can be tuned or removed. All numbers are **[DEFAULT]**.

**Tier A: build in Phase 1 (core feel; do not postpone)**
1. **Input buffering (about 0.1 s).** If `dash`, `reload`, or `shoot` is pressed shortly before the current action can accept it, remember the press and fire it as soon as allowed. Implement one reusable `InputBuffer` helper (store the press timestamp per action, consume it when the action becomes available).
2. **Hit flash.** A shared canvas-item shader with a `flash_amount` uniform that turns the sprite white for about 0.05 s on damage. Used by enemies and the player.
3. **Hitstop.** On a kill or heavy hit, set `Engine.time_scale` very low (or pause the physics step) for 30 to 50 ms, then restore. Guard against overlapping calls (never stack or leave the time scale stuck).
4. **Post-hit invulnerability (about 0.5 s) with sprite blink.** Prevents multi-hit pileup deaths. Shares the i-frame flag with dash.
5. **Spawn warning.** Enemies appear after a short marker (about 0.5 s) and cannot attack for a short grace period after spawning. Never spawn within a minimum distance of the player.

**Tier B: build during Phases 2 to 5**
6. **Weapon-weighted screen shake.** Trauma-based shake on `Camera2D` (trauma value decays over time; offset = trauma squared times noise). Each `WeaponData` gets a `shake_amount`, so a shotgun kicks harder than a pistol.
7. **Gun recoil kick.** On `weapon_fired`, offset the gun sprite backward 1 to 2 px and ease it back.
8. **Wall sliding and corner correction.** Use `move_and_slide` with sliding enabled. Nudge the player around small corner overlaps. Disable enemy-body collision during dash i-frames.
9. **Pickup magnet.** Drops within a short radius move toward the player with increasing speed.
10. **Low-ammo and reload feedback.** Mag counter turns red when low, dry-click sound on empty, and a thin reload progress bar near the crosshair or player.

**Tier C: polish phase**
11. **Camera look-ahead.** Offset the camera a few pixels toward the aim direction, smoothed.
12. **Audio pitch variation.** Randomize pitch by about 5% for shot, hit, and pickup sounds.
13. **Auto-pause on losing window focus** (`NOTIFICATION_APPLICATION_FOCUS_OUT`).
14. **Remember last equipped parts per gun** when swapping weapons at the Workbench.

---

## 13. Build Order (phases for opencode)

Build and playtest after each phase. Difficulty tuning (telegraph timing, dash cooldown, damage numbers) happens once Phases 1 to 4 are playable.

1. **Core feel, one test room:** `player.gd`, movement, aim, dash, one hardcoded weapon (pistol) with shooting, magazine, and reload, one chaser enemy, HUD for ammo and HP. **Include Game Feel Tier A (section 12b): input buffering, hit flash, hitstop, post-hit invulnerability, spawn warning.** Add Tier B items (6 to 10) as their related systems appear in Phases 2 to 5, and Tier C in the polish phase.
2. **Weapon data layer:** `WeaponData`, `WeaponPart`, `WeaponInstance`, stat computation, `PartInventory`. Replace the hardcoded pistol with a data-driven one. Add all 4 base guns with default parts.
3. **Active skills:** `ActiveSkillData`, `player_skill.gd`, the 4 skills, cooldown tracking per weapon.
4. **Enemy variety and telegraphs:** all 5 behaviors, `telegraph.gd`.
5. **Zones:** `zone_base`, combat zone with locked doors and spawn tables, portals.
6. **Reward and Workbench:** `reward_system`, `reward_choice_ui`, `workbench_system`, `workbench_ui`, relief zone, reward zone. Add enough parts to test combinations (about 3 per slot per gun, plus signature parts).
7. **Floors and bosses:** `floor_generator`, `FloorData`, zone selection, boss zone, one boss, difficulty scaling.
8. **Meta and save:** `GameManager`, unlock pool, run summary screen.
9. **Weapon visuals:** `WeaponAssembler` with real part sprites as they get drawn.
10. **Polish:** hit feedback (screen shake/flash), audio hooks via `EventBus`, chiptune integration.
11. **Quality-of-life pass:**
    - Damage numbers (toggleable).
    - Enemy health bars.
    - Off-screen indicators for lobber AoEs and chargers.
    - Colorblind-safe telegraphs (color plus shape/pattern, not color alone).
    - Pause that fully halts the run, including the Workbench and reward screens.
    - Lower priority: input buffering for dash and reload, run seed display, death recap screen, screen-shake/flash sliders, auto-save between zones, a visible current-build panel.

---

## 13b. Debug Tools, Vertical Slice, and Acceptance Criteria

### Debug tools (start in Phase 1, extend as systems arrive)
Toggle an overlay with `F1`. Debug builds only. Provide:
- God mode, refill ammo, kill all enemies, skip current zone, jump to next floor.
- Spawn enemy by id, give part by id, give/switch weapon by id.
- Time scale slider (0.1x to 2x).
- Overlay showing FPS, run seed, current floor/zone, equipped weapon's computed stats, and enemy count.
- Godot's built-in "Visible Collision Shapes" for hitbox checks.

These are essential for a roguelite: without them, testing a specific part, skill, or boss means replaying whole runs.

### Vertical slice first (scope control)
Before building everything in the full design, reach this smaller, fully playable target, then expand:
- 1 floor, with combat, relief, reward, and boss zones.
- 2 base guns (for example Pistol and Shotgun), each with its skill and signature part.
- About 10 parts in total across the slots.
- 3 enemy types (for example chaser, shooter, charger) and 1 boss.
- Workbench and Reward working, a death-and-restart loop, and Game Feel Tier A.

Only after this slice feels good, add the remaining guns, enemies, floors, meta-progression, and polish. If time is limited, a finished slice is a better outcome than a half-built full design.

### Acceptance criteria per phase (a phase is done only when these pass)
1. Move, aim, shoot, reload, and dash in a test room; kill a chaser; die and restart; no dropped inputs; stable 60 FPS.
2. Equipping or removing a part changes computed stats correctly (verify via the debug overlay); every base gun fires distinctly; invalid slot/part combinations are rejected.
3. Every skill triggers, respects its cooldown, and cooldown state stays with its weapon when swapping.
4. Every enemy telegraphs before every damaging action, and a well-timed dash avoids the damage.
5. A combat zone locks on entry, unlocks when cleared, and the portal leads to the next zone.
6. Reward zone offers valid, non-duplicate choices; the Workbench equips parts; relief zone heals.
7. A full floor including the boss can be completed, and floor 2 is measurably harder than floor 1.
8. Unlocks persist across launches; a missing or corrupted save does not crash the game.

---

## 14. Open Decisions (resolve by playtesting or by the developer)

- Exact part counts, stat values, and the rarity curve.
- Final active skills per gun.
- Number of floors per run and number of zones per floor.
- Whether weapons can be found as pickups or only via Reward/Workbench.
- Aim method for controller play.
- Boss designs.
