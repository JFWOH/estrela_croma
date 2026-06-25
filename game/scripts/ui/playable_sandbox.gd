# playable_sandbox.gd
# Controlador de apresentação e transição visual de camadas na Playable Sandbox.
extends Node2D

@onready var modulate_node: CanvasModulate = $TemporalModulate

func _ready() -> void:
	EventBus.temporal_layer_changed.connect(_on_temporal_layer_changed)
	
	# Define a cor inicial baseada na camada atual
	if modulate_node:
		var initial_color = Color(0.8, 0.92, 1.15) # present_echo (azul frio)
		if has_node("/root/TemporalLayerController"):
			var controller = get_node("/root/TemporalLayerController")
			if controller.get_layer_string() == "past":
				initial_color = Color(1.15, 0.98, 0.75) # past (dourado quente)
		modulate_node.color = initial_color

func _on_temporal_layer_changed(new_layer: String) -> void:
	if not modulate_node:
		return
		
	var target_color = Color(0.8, 0.92, 1.15) # present_echo
	if new_layer == "past":
		target_color = Color(1.15, 0.98, 0.75)
		
	# Efeito de Flash / Pulso branco brilhante na transição
	modulate_node.color = Color(1.5, 1.5, 1.5, 1.0)
	
	var tween = create_tween()
	# Interpola para a tonalidade da nova camada
	tween.tween_property(modulate_node, "color", target_color, 0.20)
