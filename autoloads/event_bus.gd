extends Node
## Global signal hub (DESIGN 5).
##
## Systems talk through these signals instead of reaching into each other by
## node path. Phase 1 emits: player_hit, enemy_hit, enemy_died, weapon_fired,
## reload_started, reload_finished, dash_used. The rest are declared now so the
## contract is stable while later phases wire them up.

signal enemy_died(enemy: Node)
signal player_hit(amount: float)
signal enemy_hit(enemy: Node, amount: float)

signal weapon_fired(weapon_name: String, damage: float)
signal reload_started(mag_size: int)
signal reload_finished(mag_size: int)
signal dash_used()
signal skill_used(skill_id: String)

signal zone_cleared(zone_type: String)
signal part_equipped(part_id: String, weapon_id: String)
signal weapon_changed(weapon_id: String)
signal floor_started(floor_index: int)
signal floor_cleared(floor_index: int)
