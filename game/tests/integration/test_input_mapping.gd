# test_input_mapping.gd
# Testes de integração para mapeamento de ações e teclas no SettingsService.
extends GutTest

func before_each() -> void:
	# Garante que o SettingsService rodou seu ready e populou o InputMap
	SettingsService.load_settings()

func test_all_mvp_actions_registered() -> void:
	var required_actions = [
		"move_left", "move_right", "move_up", "move_down", 
		"jump", "attack_primary", "ability_primary", 
		"interact", "pause", "temporal_shift"
	]
	for action in required_actions:
		assert_true(InputMap.has_action(action), "Ação '%s' deve estar registrada no InputMap" % action)

func test_action_key_bindings() -> void:
	# Valida mapeamento de move_left (A e Left Arrow)
	var move_left_events = InputMap.action_get_events("move_left")
	var has_a = false
	var has_left = false
	for event in move_left_events:
		if event is InputEventKey:
			if event.physical_keycode == KEY_A:
				has_a = true
			if event.physical_keycode == KEY_LEFT:
				has_left = true
	assert_true(has_a, "move_left deve incluir a tecla A")
	assert_true(has_left, "move_left deve incluir a seta esquerda")

	# Valida mapeamento de pause (Escape e P)
	var pause_events = InputMap.action_get_events("pause")
	var has_escape = false
	var has_p = false
	for event in pause_events:
		if event is InputEventKey:
			if event.physical_keycode == KEY_ESCAPE:
				has_escape = true
			if event.physical_keycode == KEY_P:
				has_p = true
	assert_true(has_escape, "pause deve incluir a tecla Escape")
	assert_true(has_p, "pause deve incluir a tecla P")

	# Valida mapeamento de attack_primary e ability_primary
	var attack_events = InputMap.action_get_events("attack_primary")
	var has_j = false
	var has_z = false
	for event in attack_events:
		if event is InputEventKey:
			if event.physical_keycode == KEY_J:
				has_j = true
			if event.physical_keycode == KEY_Z:
				has_z = true
	assert_true(has_j, "attack_primary deve incluir a tecla J")
	assert_true(has_z, "attack_primary deve incluir a tecla Z")

	var ability_events = InputMap.action_get_events("ability_primary")
	var has_k = false
	var has_x = false
	for event in ability_events:
		if event is InputEventKey:
			if event.physical_keycode == KEY_K:
				has_k = true
			if event.physical_keycode == KEY_X:
				has_x = true
	assert_true(has_k, "ability_primary deve incluir a tecla K")
	assert_true(has_x, "ability_primary deve incluir a tecla X")
