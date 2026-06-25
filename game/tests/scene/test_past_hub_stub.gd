# test_past_hub_stub.gd
# Testes de cena para past_hub_stub.tscn e past_hub_stub_controller.gd.
extends GutTest

var _past_hub: Node2D = null

func after_each() -> void:
	if is_instance_valid(_past_hub):
		_past_hub.free()
		
	# Limpa qualquer caixa de diálogo pendente
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			child.free()

func test_past_hub_stub_initialization_and_dialogue_flow() -> void:
	var scene_resource = load("res://scenes/levels/past_hub_stub.tscn")
	assert_not_null(scene_resource, "A cena past_hub_stub deve ser carregável")
	
	_past_hub = scene_resource.instantiate()
	get_tree().root.add_child(_past_hub)
	
	# Aguarda frames de física para processamento de call_deferred
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Deve instanciar o Player e o ObjectiveLabel
	var player = _past_hub.get_node_or_null("Player")
	assert_not_null(player, "Player deve ser instanciado na cena past_hub")
	assert_eq(player.position, Vector2(300, 628), "Kael deve aparecer na posição segura (300, 628)")
	
	var objective_label = _past_hub.get_node_or_null("ObjectiveLabel")
	assert_not_null(objective_label, "ObjectiveLabel deve estar na cena")
	assert_false(objective_label.visible, "ObjectiveLabel deve começar oculto")
	
	# Procura a caixa de diálogo instanciada
	var dialogue_box = null
	for child in _past_hub.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "DialogueBox deve ser instanciado automaticamente")
	
	# Verifica o primeiro diálogo (Narrator)
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	assert_true(dialogue_box.text_label.text.contains("Trinta anos antes"), "Primeira fala do Narrador no passado")
	
	# Simula inputs para avançar
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	dialogue_box._input(interact_event) # Avança para Narrador (segunda fala)
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	assert_true(dialogue_box.text_label.text.contains("conhecia a paz"), "Segunda fala do Narrador no passado")
	
	dialogue_box._input(interact_event) # Avança para Kael
	assert_eq(dialogue_box.speaker_label.text, "Kael")
	assert_true(dialogue_box.text_label.text.contains("onde estou"), "Fala de Kael no passado")
	
	watch_signals(EventBus)
	
	dialogue_box._input(interact_event) # Conclui
	
	await get_tree().physics_frame
	
	assert_signal_emitted(EventBus, "dialogue_finished")
	assert_true(objective_label.visible, "ObjectiveLabel deve ficar visível após conclusão")
	assert_eq(objective_label.text, "Explore o passado.", "Texto do objetivo deve ser exibido")
