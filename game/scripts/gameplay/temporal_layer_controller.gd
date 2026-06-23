# temporal_layer_controller.gd
# Controlador central responsável pela alternância de camada temporal (time_anomaly_contract).
extends Node

enum TemporalLayer {
	PAST,
	PRESENT_ECHO
}

var current_layer: TemporalLayer = TemporalLayer.PRESENT_ECHO

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("temporal_shift") and not get_tree().paused:
		toggle_layer()

func toggle_layer() -> void:
	if current_layer == TemporalLayer.PRESENT_ECHO:
		current_layer = TemporalLayer.PAST
	else:
		current_layer = TemporalLayer.PRESENT_ECHO
		
	var layer_str = get_layer_string()
	EventBus.temporal_layer_changed.emit(layer_str)
	print("[TemporalLayerController] Camada alternada para: ", layer_str)

func request_shift() -> void:
	toggle_layer()

func get_layer_string() -> String:
	match current_layer:
		TemporalLayer.PAST:
			return "past"
		TemporalLayer.PRESENT_ECHO:
			return "present_echo"
	return "present_echo"

func set_layer_from_string(layer_name: String) -> void:
	match layer_name:
		"past":
			current_layer = TemporalLayer.PAST
		"present_echo":
			current_layer = TemporalLayer.PRESENT_ECHO
	EventBus.temporal_layer_changed.emit(layer_name)
