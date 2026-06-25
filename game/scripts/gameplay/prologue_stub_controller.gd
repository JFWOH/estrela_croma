# prologue_stub_controller.gd
# Orquestrador da micro-cena de prólogo (festival) para onboarding narrativo inicial.
extends Node2D

@export var next_scene_path: String = "res://scenes/core/playable_sandbox.tscn"

@onready var objective_label: Label = $ObjectiveLabel

func _ready() -> void:
	if objective_label:
		objective_label.visible = false
	# Aguarda um frame para garantir que toda a árvore foi instanciada
	call_deferred("_start_intro_dialogue")

func _start_intro_dialogue() -> void:
	var l1 = DialogueLine.new("narrator", "O Reino de Luminária celebra trinta anos de paz.")
	var l2 = DialogueLine.new("kael", "O festival está mais cheio do que eu imaginava.")
	var l3 = DialogueLine.new("narrator", "Na arena, uma final inesperada está prestes a começar.")
	var seq = DialogueSequence.new([l1, l2, l3], "prologue_intro")
	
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
	# Ativa o objetivo na tela e permite movimentação livre de Kael
	if objective_label:
		objective_label.text = "Objetivo: Vá até a arena e fale com Lysia."
		objective_label.visible = true

func _on_portal_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_transition_to_next_scene()

func _transition_to_next_scene() -> void:
	if next_scene_path != "":
		get_tree().change_scene_to_file(next_scene_path)
