# test_prologue_stub.gd
# Testes de cena para o festival_prologue_stub.tscn e prologue_stub_controller.gd.
extends GutTest

var _prologue: Node2D = null

func before_each() -> void:
	if not EventBus.has_signal("dialogue_started"):
		EventBus.add_user_signal("dialogue_started")
	if not EventBus.has_signal("dialogue_finished"):
		EventBus.add_user_signal("dialogue_finished")

func after_each() -> void:
	if is_instance_valid(_prologue):
		_prologue.free()
		
	# Limpa qualquer caixa de diálogo pendente
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			child.free()

func test_prologue_stub_initialization_and_dialogue_flow() -> void:
	var scene_resource = load("res://scenes/levels/festival_prologue_stub.tscn")
	assert_not_null(scene_resource, "A cena festival_prologue_stub deve ser carregável")
	
	_prologue = scene_resource.instantiate()
	
	# Desativa a transição real para não quebrar a árvore de execução do GUT
	_prologue.next_scene_path = ""
	
	get_tree().root.add_child(_prologue)
	
	# Aguarda frames de física para processamento de call_deferred
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Deve instanciar o Player, o ObjectiveLabel e o DialogueBox
	var player = _prologue.get_node_or_null("Player")
	assert_not_null(player, "Player deve ser instanciado na cena de prólogo")
	
	var objective_label = _prologue.get_node_or_null("ObjectiveLabel")
	assert_not_null(objective_label, "ObjectiveLabel deve estar na cena")
	assert_false(objective_label.visible, "ObjectiveLabel deve começar oculto")
	
	var dialogue_box = null
	for child in _prologue.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "DialogueBox deve ser instanciado automaticamente")
	
	# Verifica o primeiro diálogo (Narrator)
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	assert_true(dialogue_box.text_label.text.contains("trinta anos de paz"), "Primeira fala do Narrador")
	
	# Simula inputs para avançar
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	dialogue_box._input(interact_event) # Avança para Kael
	assert_eq(dialogue_box.speaker_label.text, "Kael")
	assert_true(dialogue_box.text_label.text.contains("mais cheio"), "Fala de Kael")
	
	dialogue_box._input(interact_event) # Avança para o segundo diálogo do Narrador
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	assert_true(dialogue_box.text_label.text.contains("final inesperada"), "Segunda fala do Narrador")
	
	# Cria espia no prologue para verificar se concluiu
	watch_signals(EventBus)
	
	dialogue_box._input(interact_event) # Conclui
	
	# Aguarda a liberação diferida
	await get_tree().physics_frame
	
	assert_signal_emitted(EventBus, "dialogue_finished")
	assert_true(objective_label.visible, "ObjectiveLabel deve ficar visível após conclusão do diálogo")
	assert_true(objective_label.text.contains("Vá até a arena"), "Texto do objetivo deve ser exibido")
	
	# Simula a colisão do Player com o portal de transição
	_prologue._on_portal_body_entered(player)

