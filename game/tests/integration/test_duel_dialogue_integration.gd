# test_duel_dialogue_integration.gd
# Testes de integração entre o sistema de duelos e as sequências de diálogo pré e pós-duelo.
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
		
	# Limpa quaisquer caixas de diálogo remanescentes na raiz
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			child.free()

func test_duel_pre_dialogue_flow() -> void:
	watch_signals(EventBus)
	_controller.skip_dialogue = false
	_controller.start_duel("integration_duel")
	
	# O duelo físico NÃO deve iniciar imediatamente
	assert_eq(_controller.active_duel_id, "", "O duelo não deve começar enquanto a conversação estiver ativa")
	
	# Deve instanciar a caixa de diálogo
	var dialogue_box = null
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "A caixa de diálogo deve ser criada e adicionada à raiz")
	
	# Simula o avanço do diálogo (são 3 linhas)
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	dialogue_box._input(interact_event) # Avança para a segunda linha (Kael)
	assert_eq(_controller.active_duel_id, "", "Ainda não deve iniciar")
	
	dialogue_box._input(interact_event) # Avança para a terceira linha (Lysia)
	assert_eq(_controller.active_duel_id, "", "Ainda não deve iniciar")
	
	dialogue_box._input(interact_event) # Avança final e fecha
	
	# Aguarda frames de exclusão diferida
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_signal_emitted(EventBus, "dialogue_finished", "Sinal de término de diálogo deve ser emitido")
	assert_eq(_controller.active_duel_id, "integration_duel", "O duelo físico deve iniciar após o fim do diálogo")

func test_duel_post_dialogue_flow_on_victory() -> void:
	_controller.skip_dialogue = false
	
	# Simula o início do duelo bypassando o diálogo de introdução para testar apenas o de conclusão
	_controller.skip_dialogue = true
	_controller.start_duel("test_post_flow")
	_controller.skip_dialogue = false # Habilita para o encerramento
	
	assert_eq(_controller.active_duel_id, "test_post_flow")
	
	# Simula a derrota de Lysia
	_controller._on_combatant_defeated("lysia")
	
	# O duelo ainda não encerrou no frame 0 por causa do delay de 1.5s
	assert_eq(_controller.active_duel_id, "test_post_flow", "O duelo deve continuar ativo durante o delay de derrota")
	
	# Aguarda o atraso assíncrono de 1.5s
	await get_tree().create_timer(1.6).timeout
	
	# Agora o duelo foi finalizado
	assert_eq(_controller.active_duel_id, "", "O duelo deve estar inativo após o delay")
	
	# Deve instanciar a caixa de diálogo pós-duelo
	var dialogue_box = null
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "A caixa de diálogo pós-duelo deve ser instanciada")
	
	# Confirma que é a sequência pós-duelo (Lysia fala primeiro na vitória do Kael)
	assert_eq(dialogue_box.speaker_label.text, "Lysia")
	
	# Simula o avanço das 3 linhas do pós-duelo
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	dialogue_box._input(interact_event) # Avança para Kael
	dialogue_box._input(interact_event) # Avança para o Narrador
	dialogue_box._input(interact_event) # Fecha a primeira sequência
	
	# Aguarda frames para processar o fechamento e a criação do diálogo do incidente
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var incident_box = null
	for child in get_tree().root.get_children():
		if child is DialogueBox and child != dialogue_box:
			incident_box = child
			break
	assert_not_null(incident_box, "A caixa de diálogo do incidente temporal deve ser instanciada")
	assert_eq(incident_box.speaker_label.text, "Narrator")
	
	# Avança as 4 falas da sequência de incidente
	incident_box._input(interact_event) # Avança para Narrador (segunda fala)
	incident_box._input(interact_event) # Avança para Kael
	incident_box._input(interact_event) # Avança para Lysia
	incident_box._input(interact_event) # Fecha e dispara os efeitos do incidente
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Verifica se o flash CanvasLayer foi instanciado na raiz
	var flash_canvas = null
	for child in get_tree().root.get_children():
		if child is CanvasLayer and child != dialogue_box and child != incident_box:
			# Procura um ColorRect dentro do CanvasLayer
			for subchild in child.get_children():
				if subchild is ColorRect:
					flash_canvas = child
					break
	assert_not_null(flash_canvas, "O CanvasLayer de flash temporal deve ser criado")
	
	# Limpa o flash se ainda estiver ativo para não poluir
	if is_instance_valid(flash_canvas):
		flash_canvas.free()


func test_skip_dialogue_bypass() -> void:
	_controller.skip_dialogue = true
	_controller.start_duel("bypass_duel")
	
	assert_eq(_controller.active_duel_id, "bypass_duel", "Duelo deve começar imediatamente com skip_dialogue ativo")
	
	var dialogue_box = null
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_null(dialogue_box, "Nenhuma caixa de diálogo deve ser criada com skip_dialogue ativo")
