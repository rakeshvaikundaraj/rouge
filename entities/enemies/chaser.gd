extends EnemyBase
## Chaser: walks straight at the player, melee after a telegraph (DESIGN 9).
## Phase 1's only enemy.

func _get_data() -> Dictionary:
	return GameConstants.CHASER

func _desired_velocity(direction: Vector2, distance: float) -> Vector2:
	if distance <= attack_range:
		return Vector2.ZERO
	return direction * move_speed
