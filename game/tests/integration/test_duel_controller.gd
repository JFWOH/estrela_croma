# test_duel_controller.gd
# Testes de integração para a orquestração do duelo via DuelController.
extends GutTest

var _controller: DuelController = null
var _player: Node2D = null
var _lysia: Node2D = null

class DummyActor extends CharacterBody2D:
	var combatant: Combatant
	func _init(actor_id: String, max_hp: float) -> void:
		combatant = Combatant.new(actor_id, max_hp, 0.5)

func before_each() -> void:
	# Cria os atores e os adiciona aos respectivos grupos
	_player = DummyActor.new("kael", 100.0)
	_player.name = "Player"
	_player.add_to_group("player")
	
	_lysia = DummyActor.new("lysia", 80.0)
	_lysia.name = "LysiaRival"
	_lysia.add_to_group("rivals")
	
	get_tree().root.add_child(_player)
	get_tree().root.add_child(_lysia)
	
	_controller = DuelController.new()
	_controller.skip_dialogue = true
	_controller.next_scene_path = ""
	get_tree().root.add_child(_controller)

func after_each() -> void:
	if is_instance_valid(_player):
		_player.free()
	if is_instance_valid(_lysia):
		_lysia.free()
	if is_instance_valid(_controller):
		_controller.free()

func test_duel_start() -> void:
	watch_signals(EventBus)
	_controller.start_duel("test_duel")
	
	assert_eq(_controller.active_duel_id, "test_duel", "Active duel ID deve ser configurado")
	assert_signal_emitted(EventBus, "duel_started")
	assert_signal_emitted_with_parameters(EventBus, "duel_started", ["test_duel"])

func test_player_victory() -> void:
	watch_signals(EventBus)
	_controller.start_duel("test_duel")
	
	# Simula derrota de Lysia
	_controller._on_combatant_defeated("lysia")
	await get_tree().create_timer(1.6).timeout
	
	assert_eq(_controller.active_duel_id, "", "Duelo deve ser limpo após derrota")
	assert_eq(_controller.last_winner, "kael", "Kael deve ser o vencedor")
	assert_signal_emitted(EventBus, "duel_finished")
	assert_signal_emitted_with_parameters(EventBus, "duel_finished", ["kael", "reward_lysia_defeated"])
	
	# HP deve estar cheio
	assert_eq(_player.combatant.hp, 100.0, "HP do player deve ser restaurado")
	assert_eq(_lysia.combatant.hp, 80.0, "HP da rival deve ser restaurado")
	
	# A rivalidade deve ter evoluído para competitive
	assert_eq(_controller.rivalry_state.current_state, "competitive", "Estado de rivalidade deve evoluir")

func test_player_victory_idempotent_reward() -> void:
	# Primeiro duelo vence
	_controller.start_duel("duel_1")
	_controller._on_combatant_defeated("lysia")
	await get_tree().create_timer(1.6).timeout
	assert_eq(_controller.rivalry_state.rewards_granted.get("reward_lysia_defeated", false), true)
	
	# Segundo duelo vence
	watch_signals(EventBus)
	_controller.start_duel("duel_2")
	_controller._on_combatant_defeated("lysia")
	await get_tree().create_timer(1.6).timeout
	
	# A recompensa na segunda vez deve vir vazia no evento
	assert_signal_emitted_with_parameters(EventBus, "duel_finished", ["kael", ""])

func test_player_defeat() -> void:
	watch_signals(EventBus)
	_controller.start_duel("test_duel")
	
	# Simula derrota do Player
	_controller._on_combatant_defeated("kael")
	await get_tree().create_timer(1.6).timeout
	
	assert_eq(_controller.active_duel_id, "")
	assert_eq(_controller.last_winner, "lysia", "Lysia deve ser a vencedora")
	assert_signal_emitted_with_parameters(EventBus, "duel_finished", ["lysia", ""])
	
	# HP restaurado e nenhuma recompensa concedida
	assert_eq(_player.combatant.hp, 100.0, "HP do player deve ser restaurado")
	assert_eq(_controller.rivalry_state.rewards_granted.get("reward_lysia_defeated", false), false, "Recompensa não deve ser concedida")
