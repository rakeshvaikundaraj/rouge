class_name GameConstants
extends RefCounted
## Central gameplay constants (Phase 1).
##
## Rule (DESIGN 1b.4): no gameplay numbers in scripts. Every tunable lives here
## until Phase 2 moves the weapon/enemy values into .tres data resources.
##
## The PISTOL and CHASER dictionaries use the exact field names of WeaponData and
## EnemyData (DESIGN 6), so Phase 2 can populate the resources from them without
## renaming anything.

# --- Arena / presentation ---------------------------------------------------

const ARENA_SIZE := Vector2(480.0, 270.0)
const TILE_SIZE: int = 16

const COLOR_BACKGROUND := Color(0.07, 0.08, 0.11, 1.0)
const COLOR_WALL := Color(0.22, 0.24, 0.30, 1.0)
const COLOR_PLAYER := Color(0.31, 0.84, 1.0, 1.0)
const COLOR_PLAYER_GUN := Color(0.85, 0.95, 1.0, 1.0)
const COLOR_ENEMY_CHASER := Color(1.0, 0.36, 0.36, 1.0)
const COLOR_PROJECTILE := Color(1.0, 0.9, 0.4, 1.0)
const COLOR_TELEGRAPH := Color(1.0, 0.82, 0.2, 0.65)
const COLOR_SPAWN_WARNING := Color(0.6, 0.8, 1.0, 0.5)

# --- Player -----------------------------------------------------------------

const PLAYER_MAX_HP: int = 6
const PLAYER_MOVE_SPEED: float = 85.0
const PLAYER_ACCELERATION: float = 900.0
const PLAYER_FRICTION: float = 1200.0

# --- Dash (DESIGN 8) --------------------------------------------------------

const DASH_SPEED: float = 260.0
const DASH_DURATION: float = 0.18
const DASH_COOLDOWN: float = 0.8
const DASH_IFRAME_BUFFER: float = 0.05

# --- Combat / game feel (DESIGN 12b Tier A) ---------------------------------

const HIT_IFRAMES: float = 0.5
const HIT_FLASH_DURATION: float = 0.05
const HITSTOP_DURATION: float = 0.04
const HITSTOP_TIME_SCALE: float = 0.05
const INPUT_BUFFER_WINDOW: float = 0.1
const SPAWN_WARNING_DURATION: float = 0.5
const SPAWN_GRACE_PERIOD: float = 0.4
const SPAWN_MIN_DISTANCE: float = 96.0
const ENEMY_SPAWN_MARKER_RADIUS: float = 10.0
const MUZZLE_OFFSET: float = 9.0
const PROJECTILE_LIFETIME: float = 1.2

# --- Pistol (fields named after WeaponData, DESIGN 6) -----------------------

const PISTOL: Dictionary = {
	"id": "pistol",
	"display_name": "Pistol",
	"base_damage": 10.0,
	"base_fire_rate": 4.0,
	"base_mag_size": 8,
	"base_reload_time": 1.2,
	"base_spread": 2.0,
	"base_projectile_speed": 320.0,
	"pellets_per_shot": 1,
	"fire_mode": "semi",
}

# --- Chaser (fields named after EnemyData, DESIGN 6) -----------------------

const CHASER: Dictionary = {
	"id": "chaser",
	"max_hp": 30.0,
	"move_speed": 45.0,
	"telegraph_time": 0.45,
	"damage": 1.0,
	"behavior": "chaser",
}

const CHASER_ATTACK_RANGE: float = 22.0
const CHASER_RECOVER_TIME: float = 0.6
const CHASER_ATTACK_PAUSE: float = 0.12
const ENEMY_DECELERATION: float = 600.0

# --- Debug (DESIGN 13b) -----------------------------------------------------

const DEBUG_OVERLAY_REFRESH: float = 0.2
const DEBUG_TIME_SCALE_MIN: float = 0.1
const DEBUG_TIME_SCALE_MAX: float = 2.0
