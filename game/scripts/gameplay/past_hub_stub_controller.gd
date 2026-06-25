# past_hub_stub_controller.gd
# Orquestrador da micro-cena de hub do passado para onboarding da anomalia temporal.
extends Node2D

@onready var objective_label: Label = $ObjectiveLabel

func _ready() -> void:
	if objective_label:
		objective_label.visible = false
	# Aguarda um frame para garantir que toda a árvore foi instanciada
	call_deferred("_start_intro_dialogue")

func _start_intro_dialogue() -> void:
	var l1 = DialogueLine.new("narrator", "Trinta anos antes...")
	var l2 = DialogueLine.new("narrator", "Uma terra que ainda não conhecia a paz.")
	var l3 = DialogueLine.new("kael", "O que... onde estou?")
	var seq = DialogueSequence.new([l1, l2, l3], "past_hub_intro")
	
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	if box_scene:
		var box = box_scene.instantiate()
		add_child(box)
		box.start_dialogue(seq)
		box.dialogue_completed.connect(_on_intro_completed)
	else:
		_on_intro_completed()

func _on_intro_completed() -> void:
	if objective_label:
		objective_label.text = "Explore o passado."
		objective_label.visible = true
