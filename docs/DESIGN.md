# Top-Down Roguelite — Project Structure & Build Instructions
**Target engine:** Godot 4 (GDScript)
**Audience:** opencode (AI coding agent) — build this incrementally, phase by phase, per the order at the bottom.
**Scope note:** Prototype/personal project, not for release. Use free/open-source placeholder sprites throughout (Kenney.nl assets recommended, consistent with the other project in this workspace).

---

## 1. Design Summary (context for the agent)

- **Genre:** Top-down action roguelite, room-by-room dungeon crawler.
- **Difficulty target:** Between a bullet-heaven (auto-fire, low-skill defense) and a precision platformer (frame-perfect input). Achieved via **telegraphed enemy attacks + meaningful hit damage + a skill-expressive dash**, with no platforming-tier execution demands.
- **Controls:** Move (8-dir/analog) + Attack (single button, current weapon) + Dash (i-frame dodge, always available) + Special (cooldown ability, randomized per run from a pool of 5).
- **Run structure:** 8–15 rooms per run, branching path, ending in a boss. Permadeath. Runs ~10–15 minutes.
- **Replayability:** Upgrade-card choices after each room (synergy families), randomized special skill each run, light meta-progression between runs.

---

## 2. Folder Structure

```
res://
├── autoloads/
│   ├── game_manager.gd          # Persistent meta-progression, save/load
│   ├── run_manager.gd           # Current run state (rooms cleared, currency, upgrades held)
│   └── event_bus.gd             # Global signals (enemy_died, room_cleared, player_hit, etc.)
├── data/
│   ├── weapons/                 # WeaponData .tres resources
│   ├── specials/                # SpecialSkillData .tres resources (5 total)
│   ├── upgrades/                # UpgradeCardData .tres resources
│   ├── enemies/                 # EnemyData .tres resources
│   └── rooms/                   # RoomLayoutData .tres resources (spawn tables per room type)
├── entities/
│   ├── player/
│   │   ├── player.tscn
│   │   ├── player.gd
│   │   ├── player_dash.gd       # Dash/i-frame component
│   │   ├── player_attack.gd     # Weapon-fire component
│   │   └── player_special.gd    # Special-skill component
│   ├── enemies/
│   │   ├── enemy_base.tscn
│   │   ├── enemy_base.gd        # Shared enemy logic (health, telegraph, death)
│   │   ├── chaser.gd
│   │   ├── shooter.gd
│   │   ├── lobber.gd
│   │   ├── charger.gd
│   │   └── splitter.gd
│   └── projectiles/
│       ├── projectile_base.tscn
│       └── projectile_base.gd
├── rooms/
│   ├── room_base.tscn            # Shared room scaffold (walls, doors, spawn points)
│   ├── room_base.gd
│   ├── combat_room.tscn
│   ├── elite_room.tscn
│   ├── treasure_room.tscn
│   ├── shop_room.tscn
│   └── boss_room.tscn
├── systems/
│   ├── run_generator.gd          # Builds the branching room graph for a run
│   ├── upgrade_system.gd         # Presents 3-card choice, applies effects
│   ├── special_skill_roller.gd   # Randomly assigns 1-of-5 specials at run start
│   ├── door.gd                   # Locks/unlocks between rooms, triggers transitions
│   └── telegraph.gd              # Reusable "attack warning" visual component
├── ui/
│   ├── hud.tscn                  # HP, dash cooldown, special cooldown, currency
│   ├── upgrade_card_ui.tscn
│   ├── minimap.tscn
│   └── run_summary.tscn          # End-of-run screen (death or clear)
└── main/
    ├── main.tscn                  # Boot scene → menu → run
    └── run.tscn                    # Active-run root, holds current room instance
```

---

## 3. Autoload Singletons

### `GameManager` (persistent across runs)
- Holds meta-progression: unlocked weapons, unlocked specials (still capped at 5 active per run, but pool can grow), permanent stat nodes if added later.
- Save/load to `user://save.cfg` (mirror the pattern already used in the grapple platformer project: stable IDs, ConfigFile).
- Starts a new run by calling `RunManager.start_new_run()`.

### `RunManager` (reset every run)
- Tracks: current HP/max HP, equipped weapon, active special skill (rolled at run start), dash cooldown state, currency collected this run, upgrades taken this run, room graph + current room index.
- Exposes `apply_upgrade(upgrade: UpgradeCardData)`.
- Exposes `end_run(success: bool)` → hands off to `run_summary.tscn` and back to `GameManager`.

### `EventBus`
- Signals: `enemy_died(enemy)`, `player_hit(amount)`, `room_cleared(room)`, `door_unlocked(door)`, `upgrade_chosen(upgrade)`, `special_triggered()`, `dash_used()`.
- Decouples UI, audio, and systems from direct node references.

---

## 4. Data-Driven Resources (Custom Resource scripts)

Use `class_name` + `extends Resource` for each so designers (you) can create `.tres` instances in the editor without touching code.

### `WeaponData`
```gdscript
class_name WeaponData
extends Resource

@export var weapon_name: String
@export var damage: float
@export var fire_rate: float          # seconds between shots/swings
@export var shape: String             # "single", "spread", "melee_arc", "piercing"
@export var projectile_scene: PackedScene  # null for melee
@export var icon: Texture2D
```

### `SpecialSkillData`
```gdscript
class_name SpecialSkillData
extends Resource

@export var skill_name: String
@export var cooldown: float
@export var icon: Texture2D
@export var effect_id: String   # matched in player_special.gd via match/switch
```
Create exactly 5 `.tres` instances here (e.g. `nova_burst`, `turret_drop`, `shield_pulse`, `chain_lightning`, `time_slow`). `effect_id` drives a `match` statement in `player_special.gd` — keeps logic centralized while data stays swappable.

### `UpgradeCardData`
```gdscript
class_name UpgradeCardData
extends Resource

@export var title: String
@export var description: String
@export var family: String       # "fire", "poison", "control", "multishot", "lifesteal", "stat"
@export var icon: Texture2D
@export var effect_id: String    # matched in upgrade_system.gd
```

### `EnemyData`
```gdscript
class_name EnemyData
extends Resource

@export var enemy_name: String
@export var max_hp: float
@export var move_speed: float
@export var telegraph_time: float   # seconds of warning before attack fires
@export var damage: float
@export var behavior: String        # "chaser", "shooter", "lobber", "charger", "splitter"
```

### `RoomLayoutData`
```gdscript
class_name RoomLayoutData
extends Resource

@export var room_type: String            # "combat", "elite", "treasure", "shop", "boss"
@export var enemy_spawn_table: Array[EnemyData]
@export var difficulty_tier: int
```

---

## 5. Player Systems

### `player.gd` (root controller)
- Holds references to `player_dash.gd`, `player_attack.gd`, `player_special.gd` as child nodes/components.
- Handles HP, damage-taking (respects dash i-frames), death → `RunManager.end_run(false)`.
- Input map: `move_*` (4 or analog), `attack`, `dash`, `special`.

### `player_dash.gd`
- On input: brief speed burst (e.g. 0.15–0.2s) in current move direction (or facing direction if idle).
- Grants i-frames for the dash duration + small buffer (~0.05s) after.
- Fixed cooldown (e.g. 0.6–1s) — tune during playtesting. No resource cost, just cooldown, matching the "simple" input goal.
- Emits `EventBus.dash_used()` for VFX/audio hooks.

### `player_attack.gd`
- Reads currently equipped `WeaponData`.
- On `attack` held/pressed, fires per `fire_rate`, spawning `projectile_scene` (or doing a melee hit-check) per `shape`.
- Weapon swap: pickup nodes in rooms call `player_attack.equip(weapon_data)`.

### `player_special.gd`
- Holds the run's rolled `SpecialSkillData` (set once by `special_skill_roller.gd` at run start — **not** re-rolled mid-run, only between runs).
- On `special` press: if cooldown ready, run `match effect_id` to execute the specific effect, start cooldown, emit `EventBus.special_triggered()`.

---

## 6. Enemy Systems

### `enemy_base.gd`
- Holds `EnemyData`, current HP, state machine: `idle → telegraph → attack → recover`.
- **Telegraph is mandatory for every enemy type** — this is the core difficulty-tuning mechanism. Use `telegraph.gd` component to flash/highlight before any damaging action fires.
- On death: `EventBus.enemy_died(self)`, drop currency/pickup chance, queue_free.

### Behavior scripts (extend `enemy_base.gd`)
- `chaser.gd` — moves directly toward player, melee attack on contact after telegraph.
- `shooter.gd` — keeps distance, fires projectile after telegraph.
- `lobber.gd` — arcs a slow AoE projectile that lands with a telegraphed warning circle (classic "get out of the red zone" pattern).
- `charger.gd` — telegraphs a windup, then dashes in a straight line (punishes standing still, rewards a well-timed player dash).
- `splitter.gd` — on death, spawns 2 smaller weaker instances (adds late-run chaos without new content).

Mix 3–5 of these per combat room based on `difficulty_tier`.

---

## 7. Room & Run Flow

### `run_generator.gd`
- Builds a simple branching graph: e.g. 3 paths of 4–6 rooms converging before the boss room. Doesn't need to be a full graph algorithm — a hand-authored set of path templates picked randomly is enough for solo scope.
- Assigns `RoomLayoutData` per node based on room type distribution (mostly combat, occasional elite/treasure/shop).

### `room_base.gd`
- Instantiates enemies from its `RoomLayoutData.enemy_spawn_table` on room entry.
- Locks all `door.gd` instances until `enemy_count == 0`.
- On clear: emits `EventBus.room_cleared(self)`, unlocks doors, triggers `upgrade_system.gd` to show 3 cards (skip for treasure/shop rooms, which have their own reward flow).

### `door.gd`
- Visual lock/unlock state, handles scene transition to the next room in the graph when the player walks through.

---

## 8. Upgrade System

### `upgrade_system.gd`
- On trigger: pull 3 random `UpgradeCardData` (weighted so a card the player already has synergy with is more likely — optional nice-to-have, skip in first pass).
- Show `upgrade_card_ui.tscn`, pause gameplay, wait for selection.
- On pick: `RunManager.apply_upgrade(card)` → `match effect_id` applies the stat change, weapon mod, or special mod.

**First-pass upgrade families to implement (minimum viable set):**
1. **Stat** — +damage, +move speed, +max HP, -special cooldown, -dash cooldown
2. **Fire** — weapon applies burn-over-time
3. **Multishot** — weapon fires +1 extra projectile
4. **Lifesteal** — heal a % of damage dealt
5. **Control** — weapon applies a brief slow/knockback on hit

(Expand families later; this set alone gives combinable variety.)

---

## 9. Special Skill Pool (5, randomized per run)

Roll one at `RunManager.start_new_run()` via `special_skill_roller.gd`, store in `player_special.gd`. Suggested starting five (swap freely):
1. **Nova Burst** — AoE damage pulse centered on player.
2. **Turret Drop** — temporary stationary turret that auto-fires at nearest enemy.
3. **Shield Pulse** — brief damage immunity + knockback on activation (distinct from dash's i-frames — this one also pushes enemies back).
4. **Chain Lightning** — bounces damage between nearby enemies.
5. **Time Slow** — briefly slows all enemies/projectiles in the room (pure utility, no damage).

---

## 10. Meta-Progression (light layer)

- `GameManager` tracks currency earned across runs (separate from in-run currency) and unlocks: new weapons added to the drop pool, cosmetic-only options if desired.
- Keep this shallow — a small number of unlocks (5–10) is enough to make "one more run" feel worthwhile without turning into a grind.

---

## 11. Suggested Build Order (phases for opencode)

1. **Phase 1 — Core movement & combat loop, single test room:** `player.gd`, dash, one weapon, one enemy type (chaser), manual room with no doors/graph yet. Validate feel first.
2. **Phase 2 — Room system:** `room_base.gd`, `door.gd`, enemy spawn table, room-clear detection. Still one hardcoded room sequence (no branching yet).
3. **Phase 3 — Enemy variety:** implement all 5 behavior scripts + telegraph system.
4. **Phase 4 — Upgrade system:** 3-card UI, first-pass upgrade families, `RunManager` state tracking.
5. **Phase 5 — Special skill system:** all 5 specials, run-start roll, cooldown UI.
6. **Phase 6 — Run generation:** branching path templates, room type distribution, boss room + one boss enemy.
7. **Phase 7 — Meta-progression & save:** `GameManager` persistence, unlock pool, run summary screen.
8. **Phase 8 — Polish pass:** telegraph VFX clarity, hit feedback (screen shake/flash), audio hooks via `EventBus`, HUD.

Build and playtest after each phase before moving to the next — difficulty tuning (telegraph timing, dash cooldown, damage numbers) should happen empirically once Phase 1–3 are playable, not before.
