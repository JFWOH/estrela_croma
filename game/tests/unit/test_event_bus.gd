# test_event_bus.gd
# Testes unitários para o EventBus usando GUT.
extends GutTest

func test_event_bus_autoload_exists() -> void:
	assert_not_null(EventBus, "EventBus autoload deve estar registrado e acessível")

func test_signals_registered() -> void:
	var signals = [
		"fragment_collected",
		"ability_unlocked",
		"duel_started",
		"duel_finished",
		"rivalry_state_changed",
		"combo_attack_available",
		"damage_applied",
		"dialogue_started",
		"dialogue_finished",
		"scene_transition_requested",
		"scene_transition_completed"
	]
	
	for sig in signals:
		assert_true(EventBus.has_signal(sig), "EventBus deve possuir o sinal '%s'" % sig)

func test_signal_emission_and_parameters() -> void:
	watch_signals(EventBus)
	
	# Emissão de fragment_collected
	EventBus.fragment_collected.emit("coral")
	assert_signal_emitted(EventBus, "fragment_collected", "Sinal 'fragment_collected' deveria ter sido emitido")
	assert_signal_emitted_with_parameters(EventBus, "fragment_collected", ["coral"])
	
	# Emissão de rivalry_state_changed
	EventBus.rivalry_state_changed.emit("hostile", "competitive")
	assert_signal_emitted(EventBus, "rivalry_state_changed")
	assert_signal_emitted_with_parameters(EventBus, "rivalry_state_changed", ["hostile", "competitive"])
