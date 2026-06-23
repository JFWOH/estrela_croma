# test_temporal_object.gd
# Testes de integração para validar a ativação física e visibilidade dos nós com comportamento TemporalObject.
extends GutTest

var _temp_obj: TemporalObject = null
var _collision_shape: CollisionShape2D = null

func before_each() -> void:
	TemporalLayerController.set_layer_from_string("present_echo")
	_temp_obj = TemporalObject.new()
	_collision_shape = CollisionShape2D.new()
	var rect_shape = RectangleShape2D.new()
	rect_shape.size = Vector2(100, 100)
	_collision_shape.shape = rect_shape
	_temp_obj.add_child(_collision_shape)
	add_child_autofree(_temp_obj)

func test_always_mode_always_active() -> void:
	_temp_obj.temporal_mode = "always"
	_temp_obj._update_state(TemporalLayerController.get_layer_string())
	
	assert_true(_temp_obj.visible, "Sempre ativo deve ser visível no Present Echo")
	assert_false(_collision_shape.disabled, "Sempre ativo não deve desativar colisor no Present Echo")
	
	TemporalLayerController.toggle_layer()
	assert_true(_temp_obj.visible, "Sempre ativo deve continuar visível no Passado")
	assert_false(_collision_shape.disabled, "Sempre ativo não deve desativar colisor no Passado")

func test_past_only_mode_activation() -> void:
	_temp_obj.temporal_mode = "past_only"
	_temp_obj._update_state(TemporalLayerController.get_layer_string())
	
	assert_false(_temp_obj.visible, "Past-only deve estar invisível no Present Echo")
	
	TemporalLayerController.toggle_layer()
	await get_tree().physics_frame
	
	assert_true(_temp_obj.visible, "Past-only deve estar visível no Passado")
	assert_false(_collision_shape.disabled, "Past-only deve reativar colisor no Passado")

func test_present_echo_only_mode_activation() -> void:
	_temp_obj.temporal_mode = "present_echo_only"
	_temp_obj._update_state(TemporalLayerController.get_layer_string())
	
	assert_true(_temp_obj.visible, "Present-echo-only deve estar visível no Present Echo")
	assert_false(_collision_shape.disabled, "Present-echo-only deve estar ativo no Present Echo")
	
	TemporalLayerController.toggle_layer()
	await get_tree().physics_frame
	
	assert_false(_temp_obj.visible, "Present-echo-only deve ficar invisível no Passado")
	assert_true(_collision_shape.disabled, "Present-echo-only deve desativar colisor no Passado")
