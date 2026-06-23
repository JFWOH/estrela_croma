# temporal_object.gd
# Componente de controle para gerenciar visibilidade e colisões de elementos nas camadas temporais.
extends Node2D
class_name TemporalObject

@export_enum("past_only", "present_echo_only", "always") var temporal_mode: String = "always"

var _collision_shapes: Array[CollisionShape2D] = []
var _collision_polygons: Array[CollisionPolygon2D] = []

func _ready() -> void:
	_find_collision_nodes(self)
	if not EventBus.temporal_layer_changed.is_connected(_on_temporal_layer_changed):
		EventBus.temporal_layer_changed.connect(_on_temporal_layer_changed)
	
	var current_layer = "present_echo"
	if has_node("/root/TemporalLayerController"):
		current_layer = get_node("/root/TemporalLayerController").get_layer_string()
	_update_state(current_layer)

func _find_collision_nodes(node: Node) -> void:
	for child in node.get_children():
		if child is CollisionShape2D:
			_collision_shapes.append(child)
		elif child is CollisionPolygon2D:
			_collision_polygons.append(child)
		_find_collision_nodes(child)

func _on_temporal_layer_changed(new_layer: String) -> void:
	_update_state(new_layer)

func _update_state(layer: String) -> void:
	var should_be_active = false
	
	match temporal_mode:
		"always":
			should_be_active = true
		"past_only":
			should_be_active = (layer == "past")
		"present_echo_only":
			should_be_active = (layer == "present_echo")
			
	visible = should_be_active
	
	for shape in _collision_shapes:
		shape.set_deferred("disabled", not should_be_active)
	for poly in _collision_polygons:
		poly.set_deferred("disabled", not should_be_active)
