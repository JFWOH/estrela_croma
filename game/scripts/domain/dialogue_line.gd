# dialogue_line.gd
# Modelo de domínio lógico puro que representa uma única linha de diálogo.
class_name DialogueLine
extends RefCounted

var speaker_id: String
var text_key: String
var portrait_id: String
var emotion: String
var conditions: Dictionary

func _init(
	p_speaker_id: String,
	p_text_key: String,
	p_portrait_id: String = "",
	p_emotion: String = "",
	p_conditions: Dictionary = {}
) -> void:
	speaker_id = p_speaker_id
	text_key = p_text_key
	portrait_id = p_portrait_id
	emotion = p_emotion
	conditions = p_conditions
