# test_temporal_layer_controller.gd
# Testes unitários para validar a lógica de transição e emissão de eventos do TemporalLayerController.
extends GutTest

func before_each() -> void:
	TemporalLayerController.set_layer_from_string("present_echo")

func test_controller_initial_layer() -> void:
	assert_eq(TemporalLayerController.get_layer_string(), "present_echo", "A camada inicial padrão deve ser 'present_echo'")

func test_controller_toggle_layer() -> void:
	TemporalLayerController.toggle_layer()
	assert_eq(TemporalLayerController.get_layer_string(), "past", "A alternância de 'present_echo' deve levar para 'past'")
	
	TemporalLayerController.toggle_layer()
	assert_eq(TemporalLayerController.get_layer_string(), "present_echo", "A alternância de 'past' deve retornar para 'present_echo'")

func test_controller_emits_global_signal() -> void:
	watch_signals(EventBus)
	TemporalLayerController.toggle_layer()
	assert_signal_emitted(EventBus, "temporal_layer_changed", "O EventBus deve emitir 'temporal_layer_changed' ao alternar de camada")
	assert_signal_emitted_with_parameters(EventBus, "temporal_layer_changed", ["past"])
