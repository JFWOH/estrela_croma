# past_hub_stub_controller.gd
# Orquestrador da micro-cena de hub do passado para onboarding da anomalia temporal.
extends Node2D

@onready var objective_label: Label = $ObjectiveLabel

var _temple_dialogue_active: bool = false

func _ready() -> void:
	if objective_label:
		objective_label.visible = false
	
	if has_node("/root/TemporalLayerController"):
		get_node("/root/TemporalLayerController").set_layer_from_string("past")
	
	if has_node("CoralTemplePortal"):
		var portal = get_node("CoralTemplePortal")
		portal.body_entered.connect(_on_coral_temple_portal_body_entered)
		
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

func _on_coral_temple_portal_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _temple_dialogue_active:
		_trigger_temple_sealed_dialogue()

func _trigger_temple_sealed_dialogue() -> void:
	_temple_dialogue_active = true
	var l1 = DialogueLine.new("narrator", "A entrada para o Templo Coral está selada.")
	var l2 = DialogueLine.new("kael", "Parece que preciso de algo mais forte para abrir isto...")
	var seq = DialogueSequence.new([l1, l2], "coral_temple_sealed")
	
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	if box_scene:
		var box = box_scene.instantiate()
		add_child(box)
		box.start_dialogue(seq)
		box.dialogue_completed.connect(func():
			_temple_dialogue_active = false
		)
	else:
		_temple_dialogue_active = false
