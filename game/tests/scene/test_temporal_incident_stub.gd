# test_temporal_incident_stub.gd
# Testes específicos para validar o início e comportamento do Incidente Temporal.
extends GutTest

var _controller: DuelController = null
var _player: Node2D = null
var _lysia: Node2D = null

class DummyActor extends CharacterBody2D:
	var combatant: Combatant
	func _init(actor_id: String, max_hp: float) -> void:
		combatant = Combatant.new(actor_id, max_hp, 0.5)

func before_each() -> void:
	_player = DummyActor.new("kael", 100.0)
	_player.name = "Player"
	_player.add_to_group("player")
	
	_lysia = DummyActor.new("lysia", 80.0)
	_lysia.name = "LysiaRival"
	_lysia.add_to_group("rivals")
	
	get_tree().root.add_child(_player)
	get_tree().root.add_child(_lysia)
	
	_controller = DuelController.new()
	_controller.next_scene_path = ""
	get_tree().root.add_child(_controller)

func after_each() -> void:
	if is_instance_valid(_player):
		_player.free()
	if is_instance_valid(_lysia):
		_lysia.free()
	if is_instance_valid(_controller):
		_controller.free()
		
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			child.free()

func test_incident_does_not_trigger_before_duel() -> void:
	watch_signals(EventBus)
	assert_eq(_controller.active_duel_id, "", "Nenhum duelo deve estar ativo no início")
	assert_signal_not_emitted(EventBus, "temporal_incident_triggered")

func test_incident_dialogue_content_and_sequence() -> void:
	watch_signals(EventBus)
	_controller.skip_dialogue = false
	
	# Aciona o incidente diretamente via método
	_controller._trigger_temporal_incident()
	
	# Verifica que a caixa de diálogo foi instanciada
	var dialogue_box = null
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "A caixa de diálogo do incidente deve ser criada")
	
	# Simula o avanço das 4 falas
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	# Primeira fala (Narrador) já está na tela
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	
	dialogue_box._input(interact_event) # Segunda fala (Narrador)
	dialogue_box._input(interact_event) # Terceira fala (Kael)
	dialogue_box._input(interact_event) # Quarta fala (Lysia)
	dialogue_box._input(interact_event) # Fecha e inicia efeitos
	
	# Aguarda a conclusão dos efeitos visuais e o acionamento do callback
	await get_tree().create_timer(1.2).timeout
	
	# Valida sinal emitido
	assert_signal_emitted(EventBus, "temporal_incident_triggered")
