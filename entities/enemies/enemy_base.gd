class_name EnemyBase
extends CharacterBody2D
## Measured enemy behaviour (DESIGN 9): idle -> telegraph -> attack -> recover.
##
## Every damaging action is announced by Telegraph. Spawning also uses
## Telegraph as the spawn marker (DESIGN 12b Tier A.5), so the enemy is invisible
## and non-colliding during the warning, then gets a short no-attack grace.
##
## Phase 1 exports default to 0 and are filled from the behavior's data
## dictionary; Phase 2 replaces the source with EnemyData.

enum State { IDLE, TELEGRAPH, ATTACK, RECOVER }

@export var max_hp: float = 0.0
@export var move_speed: float = 0.0
@export var telegraph_time: float = 0.0
@export var attack_range: float = 0.0
@export var damage: float = 0.0
@export var recover_time: float = 0.0
@export var attack_pause: float = 0.0

var hp: float = 0.0

var _state: State = State.IDLE
var _state_timer: float = 0.0
var _grace_left: float = 0.0
var _spawning: bool = false

@onready var telegraph: Telegraph = $Telegraph
@onready var hit_flash: HitFlash = $HitFlash
@onready var body_visual: ColorRect = $Body
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("enemies")
	_apply_data()
	hp = max_hp
	telegraph.completed.connect(_on_telegraph_completed)
	_begin_spawn_warning()

## Behavior subclasses return their data dictionary (EnemyData field names).
func _get_data() -> Dictionary:
	return {}

func _apply_data() -> void:
	var data := _get_data()
	if data.is_empty():
		push_warning("%s: no enemy data provided." % name)
		return
	if max_hp <= 0.0:
		max_hp = float(data["max_hp"])
	if move_speed <= 0.0:
		move_speed = float(data["move_speed"])
	if telegraph_time <= 0.0:
		telegraph_time = float(data["telegraph_time"])
	if damage <= 0.0:
		damage = float(data.get("damage", 1.0))
	if attack_range <= 0.0:
		attack_range = GameConstants.CHASER_ATTACK_RANGE
	if recover_time <= 0.0:
		recover_time = GameConstants.CHASER_RECOVER_TIME
	if attack_pause <= 0.0:
		attack_pause = GameConstants.CHASER_ATTACK_PAUSE

func _begin_spawn_warning() -> void:
	_spawning = true
	velocity = Vector2.ZERO
	body_visual.visible = false
	shape.set_deferred("disabled", true)
	telegraph.radius = GameConstants.ENEMY_SPAWN_MARKER_RADIUS
	telegraph.play(GameConstants.SPAWN_WARNING_DURATION, GameConstants.COLOR_SPAWN_WARNING)

func _finish_spawn() -> void:
	_spawning = false
	body_visual.visible = true
	shape.set_deferred("disabled", false)
	_grace_left = GameConstants.SPAWN_GRACE_PERIOD
	_state = State.IDLE

func _physics_process(delta: float) -> void:
	if _spawning:
		velocity = Vector2.ZERO
		return
	if _grace_left > 0.0:
		_grace_left = maxf(0.0, _grace_left - delta)

	var player := get_tree().get_first_node_in_group("player") as Player

	match _state:
		State.IDLE:
			_tick_idle(player, delta)
		State.TELEGRAPH:
			velocity = velocity.move_toward(Vector2.ZERO, GameConstants.ENEMY_DECELERATION * delta)
			move_and_slide()
		State.ATTACK:
			_state_timer -= delta
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_state = State.RECOVER
				_state_timer = recover_time
		State.RECOVER:
			_state_timer -= delta
			velocity = velocity.move_toward(Vector2.ZERO, GameConstants.ENEMY_DECELERATION * delta)
			move_and_slide()
			if _state_timer <= 0.0:
				_state = State.IDLE

func _tick_idle(player: Player, delta: float) -> void:
	if player == null:
		velocity = velocity.move_toward(Vector2.ZERO, GameConstants.ENEMY_DECELERATION * delta)
		move_and_slide()
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	velocity = _desired_velocity(to_player.normalized(), distance)
	move_and_slide()

	if _grace_left <= 0.0 and distance <= attack_range:
		_begin_attack()

## Movement intent per behavior; base stays put.
func _desired_velocity(_direction: Vector2, _distance: float) -> Vector2:
	return Vector2.ZERO

func _begin_attack() -> void:
	_state = State.TELEGRAPH
	velocity = Vector2.ZERO
	telegraph.radius = attack_range
	telegraph.play(telegraph_time, GameConstants.COLOR_TELEGRAPH)

func _on_telegraph_completed() -> void:
	if _spawning:
		_finish_spawn()
		return
	if _state == State.TELEGRAPH:
		_resolve_attack()

func _resolve_attack() -> void:
	_state = State.ATTACK
	_state_timer = attack_pause
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	if global_position.distance_to(player.global_position) <= attack_range * 1.15:
		player.take_damage(damage)

func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	hit_flash.flash()
	EventBus.enemy_hit.emit(self, amount)
	if hp <= 0.0:
		_die()

func _die() -> void:
	EventBus.enemy_died.emit(self)
	Hitstop.hit()
	queue_free()

func get_state_name() -> String:
	return State.keys()[_state]
