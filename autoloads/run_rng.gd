extends Node
## The one and only RNG for a run (DESIGN 1b.8).
##
## Every random value (spawns, drops, reward rolls, zone order) must come from
## this generator so a run can be reproduced from its seed. The seed is shown in
## the debug overlay.

var seed_value: int = 0

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	randomize_seed()

func randomize_seed() -> void:
	_rng.randomize()
	seed_value = _rng.seed

func set_seed(value: int) -> void:
	seed_value = value
	_rng.seed = value

func randf() -> float:
	return _rng.randf()

func randf_range(from: float, to: float) -> float:
	return _rng.randf_range(from, to)

func randi() -> int:
	return _rng.randi()

func randi_range(from: int, to: int) -> int:
	return _rng.randi_range(from, to)
