# dialogue_sequence.gd
# Modelo de domínio lógico puro que orquestra uma lista sequencial de DialogueLines com suporte a filtros contextuais.
class_name DialogueSequence
extends RefCounted

var id: String = ""
var lines: Array[DialogueLine] = []
var active_lines: Array[DialogueLine] = []
var current_index: int = -1

func _init(p_lines: Array[DialogueLine] = [], p_id: String = "") -> void:
	id = p_id
	lines = p_lines
	active_lines = p_lines.duplicate()

# Filtra a sequência ativa com base no contexto (ex: {"rivalry_state": "hostile"})
func filter_by_context(context: Dictionary) -> void:
	active_lines.clear()
	for line in lines:
		var matches = true
		for cond_key in line.conditions:
			if context.has(cond_key):
				if line.conditions[cond_key] != context[cond_key]:
					matches = false
					break
			else:
				# Se a linha exige uma condição que não foi informada no contexto, ela é descartada
				matches = false
				break
		if matches:
			active_lines.append(line)

func start() -> void:
	current_index = 0

# Avança o índice e retorna a linha recém-processada. Retorna null se chegou ao fim.
func advance() -> DialogueLine:
	if is_finished():
		return null
	var line = get_current_line()
	current_index += 1
	return line

# Retorna a linha atual apontada pelo índice
func get_current_line() -> DialogueLine:
	if current_index >= 0 and current_index < active_lines.size():
		return active_lines[current_index]
	return null

# Verifica se a sequência de diálogos chegou ao fim
func is_finished() -> bool:
	return current_index < 0 or current_index >= active_lines.size()
