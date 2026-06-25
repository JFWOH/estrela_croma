# test_temporal_fallback.gd
# Teste de cena/integração para validar o reposicionamento de segurança (fallback) do Player Kael.
extends GutTest

var _sandbox_scene = load("res://scenes/core/playable_sandbox.tscn")
var _sandbox = null
var _player = null

func before_each() -> void:
	TemporalLayerController.set_layer_from_string("present_echo")
	_sandbox = _sandbox_scene.instantiate()
	add_child_autofree(_sandbox)
	_player = _sandbox.get_node("Player")

func after_each() -> void:
	if is_instance_valid(_sandbox):
		_sandbox.free()


func test_player_temporal_fallback_on_collision() -> void:
	# Define a posição inicial segura do player e garante que ela seja atualizada na física
	var initial_safe_pos = Vector2(300, 628)
	_player.global_position = initial_safe_pos
	
	# Simula o processamento físico para atualizar a safe position interna do PlayerController
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_eq(_player.last_safe_position, initial_safe_pos, "last_safe_position deve registrar a posição inicial segura")

	# Move o player para a posição da plataforma temporal do passado (PastPlatform)
	# PastPlatform está posicionada em (500, 500) com tamanho 200x40.
	# Posiciona o player exatamente no centro da plataforma para forçar a colisão
	_player.global_position = Vector2(500, 500)
	await get_tree().physics_frame
	
	watch_signals(EventBus)
	
	# Muda a camada temporal para o passado, ativando a colisão da plataforma sobre o player
	TemporalLayerController.set_layer_from_string("past")
	
	# Aguarda frames de física para processamento de colisão e fallback
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Validações
	assert_signal_emitted(EventBus, "player_temporal_fallback", "EventBus deve propagar a ativação do fallback de segurança")
	assert_eq(_player.global_position, initial_safe_pos, "O jogador deve ser teletransportado de volta para a última posição segura no chão")
	assert_eq(_player.velocity, Vector2.ZERO, "A velocidade do jogador deve ser zerada após o reposicionamento de segurança")
