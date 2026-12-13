class_name ProjectileBase
extends Area2D
## Simple player projectile (Phase 1). Damages anything with take_damage() and
## dies on any other body (walls). No enemy projectiles exist yet.

var direction: Vector2 = Vector2.RIGHT
var speed: float = 300.0
var damage: float = 10.0
var lifetime: float = 1.2

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body != null and body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
