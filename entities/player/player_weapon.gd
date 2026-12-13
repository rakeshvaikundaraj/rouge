class_name PlayerWeapon
extends Node
## Shooting, magazine and reloading (DESIGN 7, Phase 1 = one hardcoded pistol).
##
## Stats come from GameConstants.PISTOL (fields named after WeaponData) so Phase
## 2 can swap the source for a WeaponData resource without touching this logic.

signal ammo_changed(current: int, maximum: int, reloading: bool)

const PROJECTILE_SCENE := preload("res://entities/projectiles/projectile_base.tscn")

var weapon_name: String = ""
var damage: float = 0.0
var fire_interval: float = 0.25
var mag_size: int = 1
var reload_time: float = 1.0
var spread_degrees: float = 0.0
var projectile_speed: float = 300.0
var pellets_per_shot: int = 1
var fire_mode: String = "semi"

var current_mag: int = 0

var _reloading: bool = false
var _reload_left: float = 0.0
var _cooldown_left: float = 0.0
var _aim_origin: Vector2 = Vector2.ZERO
var _aim_direction: Vector2 = Vector2.RIGHT
var _input_buffer: InputBuffer = null

func _ready() -> void:
	_load_stats()
	current_mag = mag_size
	if _input_buffer == null:
		_input_buffer = InputBuffer.new()

func _load_stats() -> void:
	var data: Dictionary = GameConstants.PISTOL
	weapon_name = str(data["display_name"])
	damage = float(data["base_damage"])
	var fire_rate := maxf(0.01, float(data["base_fire_rate"]))
	fire_interval = 1.0 / fire_rate
	mag_size = int(data["base_mag_size"])
	reload_time = float(data["base_reload_time"])
	spread_degrees = float(data["base_spread"])
	projectile_speed = float(data["base_projectile_speed"])
	pellets_per_shot = int(data["pellets_per_shot"])
	fire_mode = str(data["fire_mode"])

func set_input_buffer(buffer: InputBuffer) -> void:
	_input_buffer = buffer

func set_aim(origin: Vector2, direction: Vector2) -> void:
	_aim_origin = origin
	_aim_direction = direction

func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)

	if _reloading:
		_reload_left -= delta
		if _reload_left <= 0.0:
			_finish_reload()

	if _input_buffer == null:
		return

	if Input.is_action_just_pressed("shoot"):
		_input_buffer.press("shoot")
	elif fire_mode == "auto" and Input.is_action_pressed("shoot"):
		_input_buffer.press("shoot")
	if Input.is_action_just_pressed("reload"):
		_input_buffer.press("reload")

	if _input_buffer.consume("reload"):
		start_reload()

	# A dash never cancels a reload (DESIGN 7), so firing stays blocked here but
	# the reload timer above keeps running.
	if _reloading or _cooldown_left > 0.0:
		return

	if current_mag > 0:
		if _input_buffer.consume("shoot"):
			_fire()
	elif _input_buffer.has("shoot"):
		# Empty trigger pull auto-reloads (DESIGN 7).
		start_reload()

func start_reload() -> void:
	if _reloading or current_mag >= mag_size:
		return
	_reloading = true
	_reload_left = reload_time
	EventBus.reload_started.emit(mag_size)
	_emit_ammo()

func _finish_reload() -> void:
	_reloading = false
	_reload_left = 0.0
	current_mag = mag_size
	EventBus.reload_finished.emit(mag_size)
	_emit_ammo()

func _fire() -> void:
	current_mag -= 1
	_cooldown_left = fire_interval

	var spread := deg_to_rad(spread_degrees)
	for _i in pellets_per_shot:
		var angle := 0.0
		if spread > 0.0:
			angle = RunRNG.randf_range(-spread * 0.5, spread * 0.5)
		_spawn_projectile(_aim_direction.rotated(angle))

	EventBus.weapon_fired.emit(weapon_name, damage)
	_emit_ammo()

func _spawn_projectile(direction: Vector2) -> void:
	var projectile := PROJECTILE_SCENE.instantiate() as ProjectileBase
	projectile.direction = direction
	projectile.speed = projectile_speed
	projectile.damage = damage
	projectile.lifetime = GameConstants.PROJECTILE_LIFETIME

	var container := get_tree().get_first_node_in_group("projectile_container")
	if container == null:
		container = get_tree().current_scene
	container.add_child(projectile)
	projectile.global_position = _aim_origin + direction * GameConstants.MUZZLE_OFFSET

## Debug hook (DESIGN 13b: refill ammo cheat).
func refill_ammo() -> void:
	_reloading = false
	_reload_left = 0.0
	current_mag = mag_size
	_emit_ammo()

func emit_ammo_state() -> void:
	_emit_ammo()

func get_stats_text() -> String:
	return "%s  %d/%d  reload %.2fs" % [weapon_name, current_mag, mag_size, reload_time]

func _emit_ammo() -> void:
	ammo_changed.emit(current_mag, mag_size, _reloading)
