# prologue_stub_controller.gd
# Orquestrador da micro-cena de prólogo (festival) para onboarding narrativo inicial.
extends Node2D

@export var next_scene_path: String = "res://scenes/core/playable_sandbox.tscn"

func _ready() -> void:
	# Aguarda um frame para garantir que toda a árvore foi instanciada
	call_deferred("_start_intro_dialogue")

func _start_intro_dialogue() -> void:
	var l1 = DialogueLine.new("kael", "O festival de 30 anos de Luminária... Tudo parece em paz.")
	var l2 = DialogueLine.new("lysia", "Não por muito tempo. Kael, você está pronto?")
	var seq = DialogueSequence.new([l1, l2], "prologue_intro")
	
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	if box_scene:
		var box = box_scene.instantiate()
		add_child(box)
		box.start_dialogue(seq)
		box.dialogue_completed.connect(_on_intro_completed)
	else:
		# Se não puder carregar, transiciona imediatamente por segurança
		_on_intro_completed()

func _on_intro_completed() -> void:
	# Transiciona para a sandbox real de duelo
	if next_scene_path != "":
		get_tree().change_scene_to_file(next_scene_path)
