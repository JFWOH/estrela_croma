# dialogue_box.gd
# Caixa de diálogo visual que apresenta a conversação sequencial com acessibilidade e controle manual.
extends CanvasLayer
class_name DialogueBox

signal dialogue_completed

@onready var speaker_label: Label = $Panel/MarginContainer/VBoxContainer/SpeakerLabel
@onready var text_label: Label = $Panel/MarginContainer/VBoxContainer/TextLabel

var active_sequence: DialogueSequence = null
var _sequence_id_cached: String = ""

func _ready() -> void:
	# Define process_mode como Always para garantir que processe input mesmo se a árvore pausar
	process_mode = Node.PROCESS_MODE_ALWAYS

# Inicializa e começa a exibir a sequência de diálogo
func start_dialogue(p_sequence: DialogueSequence) -> void:
	active_sequence = p_sequence
	_sequence_id_cached = p_sequence.id
	active_sequence.start()
	_update_ui()
	
	if EventBus.has_signal("dialogue_started"):
		EventBus.dialogue_started.emit(_sequence_id_cached)

func _input(event: InputEvent) -> void:
	if active_sequence == null:
		return
		
	# Avança de forma resiliente com: interact (E), attack_primary (J/Z), jump (Espaço), ui_accept (Enter), ui_select ou Clique Esquerdo do Mouse
	var should_advance = false
	if event.is_action_pressed("interact") or event.is_action_pressed("attack_primary") or event.is_action_pressed("jump"):
		should_advance = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		should_advance = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			should_advance = true
		elif event.physical_keycode == KEY_E or event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_ENTER or event.physical_keycode == KEY_KP_ENTER:
			should_advance = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		should_advance = true
		
	if should_advance:
		get_viewport().set_input_as_handled() # Consome o input para evitar propagação ao gameplay
		_advance_dialogue()

func _advance_dialogue() -> void:
	active_sequence.advance()
	if active_sequence.is_finished():
		_close_dialogue()
	else:
		_update_ui()

func _update_ui() -> void:
	var line = active_sequence.get_current_line()
	if line:
		# Exibe o falante e o texto (pode ser chave de tradução futuramente)
		speaker_label.text = line.speaker_id.capitalize()
		text_label.text = line.text_key
	else:
		_close_dialogue()

func _close_dialogue() -> void:
	active_sequence = null
	
	dialogue_completed.emit()
	if EventBus.has_signal("dialogue_finished"):
		EventBus.dialogue_finished.emit(_sequence_id_cached)
		
	call_deferred("queue_free")
