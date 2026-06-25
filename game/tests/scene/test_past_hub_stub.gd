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
	# Reseta camada temporal para um estado conhecido antes do teste
	if has_node("/root/TemporalLayerController"):
		get_node("/root/TemporalLayerController").set_layer_from_string("present_echo")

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

func test_coral_temple_portal_presence() -> void:
	var scene_resource = load("res://scenes/levels/past_hub_stub.tscn")
	_past_hub = scene_resource.instantiate()
	get_tree().root.add_child(_past_hub)
	
	await get_tree().physics_frame
	
	var portal = _past_hub.get_node_or_null("CoralTemplePortal")
	assert_not_null(portal, "O portal do Templo Coral deve estar na cena")
	assert_true(portal is Area2D, "O portal do Templo Coral deve ser do tipo Area2D")
	
	var collision = portal.get_node_or_null("CollisionShape2D")
	assert_not_null(collision, "Portal deve possuir um CollisionShape2D")
	assert_false(collision.disabled, "O colisor do portal deve estar ativo")

func test_coral_temple_portal_interaction() -> void:
	var scene_resource = load("res://scenes/levels/past_hub_stub.tscn")
	_past_hub = scene_resource.instantiate()
	get_tree().root.add_child(_past_hub)
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Fecha primeiro o diálogo introdutório para evitar sobreposição
	var intro_box = null
	for child in _past_hub.get_children():
		if child is DialogueBox:
			intro_box = child
			break
	if intro_box:
		intro_box._close_dialogue()
		
	await get_tree().physics_frame
	
	var portal = _past_hub.get_node("CoralTemplePortal")
	var player = _past_hub.get_node("Player")
	
	# Simula o player entrando na Area2D do portal
	portal.body_entered.emit(player)
	
	await get_tree().physics_frame
	
	# Deve instanciar uma nova DialogueBox do selamento do templo
	var dialogue_box = null
	for child in _past_hub.get_children():
		if child is DialogueBox:
			dialogue_box = child
			break
	assert_not_null(dialogue_box, "DialogueBox de selamento do templo deve ser criada")
	
	# Verifica as falas
	assert_eq(dialogue_box.speaker_label.text, "Narrator")
	assert_true(dialogue_box.text_label.text.contains("Templo Coral está selada"), "Mensagem de selamento do templo")
	
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	dialogue_box._input(interact_event) # Avança para Kael
	assert_eq(dialogue_box.speaker_label.text, "Kael")
	assert_true(dialogue_box.text_label.text.contains("preciso de algo mais forte"), "Reação de Kael ao selamento")
	
	dialogue_box._input(interact_event) # Conclui
	
	await get_tree().physics_frame
	assert_false(_past_hub._temple_dialogue_active, "O controle de diálogo do templo deve ser desativado pós-conclusão")

func test_past_hub_temporal_platforms() -> void:
	if not has_node("/root/TemporalLayerController"):
		return
	var temp_controller = get_node("/root/TemporalLayerController")
	temp_controller.set_layer_from_string("past")
	
	var scene_resource = load("res://scenes/levels/past_hub_stub.tscn")
	_past_hub = scene_resource.instantiate()
	get_tree().root.add_child(_past_hub)
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var temp_platform = _past_hub.get_node_or_null("TemporalPlatform")
	assert_not_null(temp_platform, "A plataforma temporal deve existir")
	assert_true(temp_platform is TemporalObject, "Deve possuir script TemporalObject")
	
	# Como carregamos a cena e forçamos para "past", ela deve estar visível e com colisor ativo
	assert_true(temp_platform.visible, "A plataforma de passado deve ser visível na camada past")
	
	var collision = temp_platform.get_node("StaticBody2D/CollisionShape2D")
	assert_false(collision.disabled, "O colisor da plataforma deve estar ativo na camada past")
	
	# Alterna para o presente
	temp_controller.set_layer_from_string("present_echo")
	
	# Espera o processamento deferred da desativação do colisor
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_false(temp_platform.visible, "A plataforma do passado deve ficar invisível na camada de eco do presente")
	assert_true(collision.disabled, "O colisor da plataforma deve ser desabilitado na camada de eco do presente")
	
	# Retorna para o passado
	temp_controller.set_layer_from_string("past")
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_true(temp_platform.visible, "A plataforma deve voltar a ser visível")
	assert_false(collision.disabled, "O colisor deve voltar a ficar ativo")
