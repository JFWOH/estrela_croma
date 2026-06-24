# test_rivalry_state.gd
# Testes unitários do domínio do estado de rivalidade.
extends GutTest

var _state: RivalryState = null

func before_each() -> void:
	_state = RivalryState.new()

func test_initial_state() -> void:
	assert_eq(_state.current_state, "hostile", "Estado inicial deve ser hostile")
	assert_eq(_state.rewards_granted.size(), 0, "Nenhuma recompensa deve estar concedida no início")

func test_transition_to_valid_state() -> void:
	watch_signals(EventBus)
	var success = _state.transition_to("competitive")
	assert_true(success, "Transição para competitive deve ser permitida")
	assert_eq(_state.current_state, "competitive", "Estado deve ser competitive")
	assert_signal_emitted_with_parameters(EventBus, "rivalry_state_changed", ["hostile", "competitive"])

func test_transition_to_invalid_state() -> void:
	var success = _state.transition_to("invalid_state_name")
	assert_false(success, "Transição para estado inválido deve falhar")
	assert_eq(_state.current_state, "hostile", "Estado deve permanecer hostile")

func test_transition_to_same_state() -> void:
	var success = _state.transition_to("hostile")
	assert_false(success, "Transição para o mesmo estado deve falhar")

func test_reward_granting_is_idempotent() -> void:
	var success1 = _state.grant_reward("reward_lysia_defeated")
	assert_true(success1, "Primeira concessão da recompensa deve ter sucesso")
	assert_true(_state.rewards_granted.get("reward_lysia_defeated", false), "Recompensa deve estar marcada como concedida")
	
	var success2 = _state.grant_reward("reward_lysia_defeated")
	assert_false(success2, "Segunda concessão da recompensa na mesma sessão deve falhar")
