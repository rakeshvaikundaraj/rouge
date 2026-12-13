class_name HitFlash
extends Node
## Reusable component: flashes a sibling/assigned CanvasItem white on damage
## (DESIGN 12b Tier A.2). Each instance owns its own ShaderMaterial so one
## enemy flashing never flashes the others.

const HIT_FLASH_SHADER := preload("res://shaders/hit_flash.gdshader")

@export var target: CanvasItem

var _material: ShaderMaterial = null
var _tween: Tween = null

func _ready() -> void:
	if target == null:
		target = get_parent() as CanvasItem
	if target == null:
		push_warning("HitFlash: no target CanvasItem assigned.")
		return
	_material = ShaderMaterial.new()
	_material.shader = HIT_FLASH_SHADER
	target.material = _material

func flash(duration: float = -1.0) -> void:
	if _material == null:
		return
	if duration <= 0.0:
		duration = GameConstants.HIT_FLASH_DURATION
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_set_flash(1.0)
	_tween = create_tween()
	_tween.tween_method(_set_flash, 1.0, 0.0, duration)

func _set_flash(value: float) -> void:
	if _material == null:
		return
	_material.set_shader_parameter("flash_amount", value)
