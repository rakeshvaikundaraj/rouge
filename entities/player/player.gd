class_name Player
extends CharacterBody2D
## Player controller (DESIGN 8). Movement, aim, damage, dash hand-off.
## Shooting/reloading lives in PlayerWeapon, dash timing in PlayerDash, so this
## script stays a coordinator rather than a monolith (DESIGN 1b.6).

signal health_changed(current: int, maximum: int)
signal weapon_ammo_changed(current: int, maximum: int, reloading: bool)

@onready var dash: PlayerDash = $PlayerDash
@onready var weapon: PlayerWeapon = $PlayerWeapon
@onready var hit_flash: HitFlash = $HitFlash
@onready var body_visual: ColorRect = $Body
@onready var gun_visual: ColorRect = $Gun

var max_hp: int = GameConstants.PLAYER_MAX_HP
var hp: int = GameConstants.PLAYER_MAX_HP
var aim_direction: Vector2 = Vector2.RIGHT

var _input_buffer := InputBuffer.new()
var _invulnerable_time: float = 0.0
var _blink_time: float = 0.0

func _ready() -> void:
	weapon.set_input_buffer(_input_buffer)
	weapon.ammo_changed.connect(_on_weapon_ammo_changed)
	health_changed.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
	aim_direction = _read_aim_direction()
	_update_gun_visual()
	_tick_invulnerability(delta)

	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if Input.is_action_just_pressed("dash"):
		_input_buffer.press("dash")

	if dash.is_active():
		velocity = dash.get_velocity()
	else:
		if dash.can_start() and _input_buffer.consume("dash"):
			var dash_direction := move_input
			if dash_direction == Vector2.ZERO:
				dash_direction = aim_direction
			dash.try_start(dash_direction)
			_invulnerable_time = maxf(_invulnerable_time, GameConstants.DASH_IFRAME_BUFFER)
		if dash.is_active():
			velocity = dash.get_velocity()
		else:
			_apply_movement(move_input, delta)

	dash.tick(delta)
	move_and_slide()

	weapon.set_aim(global_position, aim_direction)

func _apply_movement(move_input: Vector2, delta: float) -> void:
	var target_velocity := move_input * GameConstants.PLAYER_MOVE_SPEED
	var rate := GameConstants.PLAYER_ACCELERATION
	if move_input == Vector2.ZERO:
		rate = GameConstants.PLAYER_FRICTION
	velocity = velocity.move_toward(target_velocity, rate * delta)

## Aim reading is isolated here so it can later be swapped for stick aim
## without touching the rest of the controller (DESIGN 8).
func _read_aim_direction() -> Vector2:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length_squared() < 0.0001:
		return aim_direction
	return to_mouse.normalized()

func _update_gun_visual() -> void:
	gun_visual.rotation = aim_direction.angle()

func _tick_invulnerability(delta: float) -> void:
	_invulnerable_time = maxf(0.0, _invulnerable_time - delta)
	_blink_time += delta
	var alpha := 1.0
	if _invulnerable_time > 0.0:
		alpha = 0.35 if fmod(_blink_time, 0.1) < 0.05 else 1.0
	body_visual.modulate.a = alpha
	gun_visual.modulate.a = alpha

func is_invulnerable() -> bool:
	return _invulnerable_time > 0.0 or dash.is_active()

func take_damage(amount: float) -> void:
	if hp <= 0:
		return
	if RunManager.god_mode:
		return
	if is_invulnerable():
		return

	hp = maxi(0, hp - int(round(amount)))
	_invulnerable_time = GameConstants.HIT_IFRAMES
	RunManager.hp = hp
	hit_flash.flash()
	EventBus.player_hit.emit(amount)
	health_changed.emit(hp, max_hp)

	if hp <= 0:
		_die()

func _die() -> void:
	Hitstop.hit()
	RunManager.end_run(false)

## Debug hook (DESIGN 13b: refill ammo cheat).
func refill_ammo() -> void:
	weapon.refill_ammo()

func get_weapon_stats_text() -> String:
	return weapon.get_stats_text()

func emit_weapon_state() -> void:
	weapon.emit_ammo_state()

func _on_weapon_ammo_changed(current: int, maximum: int, reloading: bool) -> void:
	weapon_ammo_changed.emit(current, maximum, reloading)
