extends CanvasLayer
## Debug overlay + cheats (DESIGN 13b). Debug builds only.
##
## Phase 1 implements only the cheats that have something to act on:
##   F1 overlay, F2 god mode, F3 refill ammo, F4 kill all, F5 spawn chaser,
##   plus a time-scale slider. Zone/part/floor cheats are stubbed until the
##   systems they act on exist.

const CHASER_SCENE := preload("res://entities/enemies/chaser.tscn")

var _panel: PanelContainer
var _text: RichTextLabel
var _time_slider: HSlider

var _refresh_left: float = 0.0

func _ready() -> void:
	if not OS.is_debug_build():
		visible = false
		set_process(false)
		set_process_input(false)
		return
	_build_ui()
	visible = false

func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.position = Vector2(4.0, 132.0)
	_panel.custom_minimum_size = Vector2(260.0, 0.0)
	add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_bottom", 4)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	margin.add_child(vbox)

	_text = RichTextLabel.new()
	_text.bbcode_enabled = false
	_text.fit_content = true
	_text.custom_minimum_size = Vector2(246.0, 72.0)
	_text.add_theme_font_size_override("normal_font_size", 9)
	vbox.add_child(_text)

	var scale_label := Label.new()
	scale_label.text = "Time scale"
	scale_label.add_theme_font_size_override("font_size", 9)
	vbox.add_child(scale_label)

	_time_slider = HSlider.new()
	_time_slider.min_value = GameConstants.DEBUG_TIME_SCALE_MIN
	_time_slider.max_value = GameConstants.DEBUG_TIME_SCALE_MAX
	_time_slider.step = 0.05
	_time_slider.value = 1.0
	_time_slider.custom_minimum_size = Vector2(246.0, 10.0)
	_time_slider.value_changed.connect(_on_time_scale_changed)
	vbox.add_child(_time_slider)

	var hints := Label.new()
	hints.text = "F1 toggle  F2 god  F3 ammo  F4 kill  F5 chaser"
	hints.add_theme_font_size_override("font_size", 8)
	hints.modulate = Color(1.0, 1.0, 1.0, 0.6)
	vbox.add_child(hints)

func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_left -= delta
	if _refresh_left > 0.0:
		return
	_refresh_left = GameConstants.DEBUG_OVERLAY_REFRESH
	_refresh_text()

func _refresh_text() -> void:
	if _text == null:
		return
	var enemy_count := get_tree().get_nodes_in_group("enemies").size()
	var player := get_tree().get_first_node_in_group("player") as Player
	var pistol: Dictionary = GameConstants.PISTOL
	var lines: PackedStringArray = []
	lines.append("FPS %d    Seed %s" % [Engine.get_frames_per_second(), str(RunRNG.seed_value)])
	lines.append("Floor %d    Zone %s    Enemies %d" % [
		RunManager.floor_index,
		RunManager.current_zone_type if RunManager.current_zone_type != "" else "-",
		enemy_count,
	])
	lines.append("%s: dmg %.0f  rof %.1f/s  mag %d  reload %.2fs" % [
		str(pistol["display_name"]),
		float(pistol["base_damage"]),
		float(pistol["base_fire_rate"]),
		int(pistol["base_mag_size"]),
		float(pistol["base_reload_time"]),
	])
	lines.append("spread %.1f deg  proj %.0f px/s  pellets %d  %s" % [
		float(pistol["base_spread"]),
		float(pistol["base_projectile_speed"]),
		int(pistol["pellets_per_shot"]),
		str(pistol["fire_mode"]),
	])
	if player != null:
		lines.append("Player hp %d/%d  %s" % [player.hp, player.max_hp, player.get_weapon_stats_text()])
	else:
		lines.append("Player: none")
	lines.append("God %s    Time scale %.2f" % [
		"ON" if RunManager.god_mode else "off",
		Engine.time_scale,
	])
	_text.text = "\n".join(lines)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if not key.pressed or key.echo:
			return
		match key.keycode:
			KEY_F1:
				visible = not visible
				_refresh_left = 0.0
			KEY_F2:
				_toggle_god_mode()
			KEY_F3:
				_refill_ammo()
			KEY_F4:
				_kill_all_enemies()
			KEY_F5:
				spawn_enemy("chaser")

func _toggle_god_mode() -> void:
	RunManager.god_mode = not RunManager.god_mode

func _refill_ammo() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("refill_ammo"):
		player.refill_ammo()

func _kill_all_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("take_damage"):
			enemy.take_damage(9999.0)

func _on_time_scale_changed(value: float) -> void:
	Engine.time_scale = value

func spawn_enemy(enemy_id: String) -> void:
	if enemy_id != "chaser":
		push_warning("Debug: spawn_enemy('%s') is not available until Phase 4." % enemy_id)
		return
	var container := get_tree().get_first_node_in_group("enemy_container")
	if container == null:
		push_warning("Debug: no node in group 'enemy_container'.")
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	var spawn_position := GameConstants.ARENA_SIZE * 0.5
	for _i in 8:
		var candidate := GameConstants.ARENA_SIZE * 0.5 + Vector2(
			RunRNG.randf_range(-140.0, 140.0),
			RunRNG.randf_range(-90.0, 90.0)
		)
		if player == null or candidate.distance_to(player.global_position) >= GameConstants.SPAWN_MIN_DISTANCE:
			spawn_position = candidate
			break
	var enemy := CHASER_SCENE.instantiate()
	container.add_child(enemy)
	(enemy as Node2D).global_position = spawn_position

# --- Stubbed until the systems they act on exist (DESIGN 13b) ---------------

func skip_current_zone() -> void:
	push_warning("Debug: skip_current_zone is stubbed until Phase 5 (zones).")

func jump_to_next_floor() -> void:
	push_warning("Debug: jump_to_next_floor is stubbed until Phase 7 (floors).")

func give_part(part_id: String) -> void:
	push_warning("Debug: give_part('%s') is stubbed until Phase 2 (weapon data)." % part_id)

func switch_weapon(weapon_id: String) -> void:
	push_warning("Debug: switch_weapon('%s') is stubbed until Phase 2 (weapon data)." % weapon_id)
