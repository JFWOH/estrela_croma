# test_dialogue_box.gd
# Testes de cena/apresentação para o componente DialogueBox.
extends GutTest

var _dialogue_box: DialogueBox = null

func before_each() -> void:
	# Garante que o EventBus tenha os sinais registrados
	if not EventBus.has_signal("dialogue_started"):
		EventBus.add_user_signal("dialogue_started")
	if not EventBus.has_signal("dialogue_finished"):
		EventBus.add_user_signal("dialogue_finished")

func after_each() -> void:
	if is_instance_valid(_dialogue_box):
		_dialogue_box.free()

func test_dialogue_box_instantiation_and_presentation() -> void:
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	assert_not_null(box_scene, "A cena dialogue_box deve ser carregável")
	
	_dialogue_box = box_scene.instantiate()
	get_tree().root.add_child(_dialogue_box)
	
	assert_not_null(_dialogue_box.speaker_label, "SpeakerLabel deve estar instanciado")
	assert_not_null(_dialogue_box.text_label, "TextLabel deve estar instanciado")
	
	watch_signals(EventBus)
	watch_signals(_dialogue_box)
	
	var line1 = DialogueLine.new("kael", "Ola Lysia")
	var line2 = DialogueLine.new("lysia", "Vamos duelar")
	var seq = DialogueSequence.new([line1, line2])
	
	_dialogue_box.start_dialogue(seq)
	
	# Verifica se os sinais de início foram emitidos
	assert_signal_emitted(EventBus, "dialogue_started", "EventBus deve emitir dialogue_started")
	
	# Verifica conteúdo inicial
	assert_eq(_dialogue_box.speaker_label.text, "Kael", "Speaker exibido corretamente")
	assert_eq(_dialogue_box.text_label.text, "Ola Lysia", "Texto de diálogo exibido corretamente")
	
	# Simula o avanço manual via input Action "interact"
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	_dialogue_box._input(interact_event)
	
	# Deve mostrar a segunda linha
	assert_eq(_dialogue_box.speaker_label.text, "Lysia", "Speaker atualizado corretamente")
	assert_eq(_dialogue_box.text_label.text, "Vamos duelar", "Texto de diálogo atualizado corretamente")
	assert_false(_dialogue_box.active_sequence == null, "Sequência ainda deve estar ativa")
	
	# Simula o avanço final para fechar a caixa de diálogo
	_dialogue_box._input(interact_event)
	
	# Os sinais e propriedades de limpeza já estão prontos síncronamente
	assert_signal_emitted(_dialogue_box, "dialogue_completed", "DialogueBox deve emitir dialogue_completed ao terminar")
	assert_signal_emitted(EventBus, "dialogue_finished", "EventBus deve emitir dialogue_finished globalmente")
	assert_null(_dialogue_box.active_sequence, "Sequência ativa deve ser limpa")
	
	# Aguarda frames para processar o queue_free()
	await get_tree().physics_frame

func test_dialogue_box_resilient_input_fallbacks() -> void:
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	_dialogue_box = box_scene.instantiate()
	get_tree().root.add_child(_dialogue_box)
	
	var line1 = DialogueLine.new("kael", "Texto 1")
	var line2 = DialogueLine.new("lysia", "Texto 2")
	var line3 = DialogueLine.new("kael", "Texto 3")
	var seq = DialogueSequence.new([line1, line2, line3])
	
	_dialogue_box.start_dialogue(seq)
	
	# 1. Avança usando tecla Enter física (InputEventKey)
	var key_enter = InputEventKey.new()
	key_enter.keycode = KEY_ENTER
	key_enter.pressed = true
	_dialogue_box._input(key_enter)
	assert_eq(_dialogue_box.speaker_label.text, "Lysia", "Avancou para Lysia com tecla Enter física")
	
	# 2. Avança usando mouse click esquerdo (InputEventMouseButton)
	var click_event = InputEventMouseButton.new()
	click_event.button_index = MOUSE_BUTTON_LEFT
	click_event.pressed = true
	_dialogue_box._input(click_event)
	assert_eq(_dialogue_box.speaker_label.text, "Kael", "Avancou para Kael com clique do mouse")
	
	# Limpa
	_dialogue_box.free()
	_dialogue_box = null

