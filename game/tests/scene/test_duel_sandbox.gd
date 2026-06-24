# test_duel_sandbox.gd
# Testes de cena integrando o fluxo de duelo na Playable Sandbox.
extends GutTest

func test_sandbox_duel_setup_and_interaction() -> void:
	var scene_resource = load("res://scenes/core/playable_sandbox.tscn")
	assert_not_null(scene_resource, "A cena sandbox deve ser carregável")
	
	var sandbox = scene_resource.instantiate()
	get_tree().root.add_child(sandbox)
	
	var player = sandbox.get_node("Player")
	var lysia = sandbox.get_node("LysiaRival")
	var controller = sandbox.get_node("DuelController")
	
	assert_not_null(player, "Player deve existir")
	assert_not_null(lysia, "Lysia deve existir")
	assert_not_null(controller, "DuelController deve existir")
	
	# Posição inicial segura
	assert_eq(lysia.position, Vector2(1000, 628), "Lysia deve ser instanciada na posição correta")
	
	# IA deve iniciar desabilitada
	assert_false(lysia.is_ia_enabled, "A IA de Lysia deve iniciar desabilitada")
	
	# 1. Início do duelo via proximidade e simulando interact
	# Coloca o player a 100px de Lysia (raio limite de 120px)
	player.global_position = lysia.global_position - Vector2(100, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Simula o pressionar da ação "interact"
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	controller._unhandled_input(interact_event)
	
	assert_eq(controller.active_duel_id, "sandbox_duel", "Duelo deve iniciar com ID 'sandbox_duel'")
	assert_true(lysia.is_ia_enabled, "A IA de Lysia deve ser habilitada ao iniciar o duelo")
	
	# 2. IA determinística de Lysia: movimentação se longe
	# Movemos o player para 200px de distância de Lysia
	player.global_position = lysia.global_position - Vector2(200, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Como Lysia está a 200px (distância horizontal > 120px), a IA deve fazê-la mover-se para a esquerda (direção ao player)
	assert_lt(lysia.velocity.x, 0.0, "Lysia deve mover-se para a esquerda em direção ao player se longe")
	
	# 3. IA determinística de Lysia: ataque se perto e cooldown permite
	# Posicionamos o player a 50px de Lysia (dentro do alcance de 80px)
	player.global_position = lysia.global_position - Vector2(50, 0)
	
	# Reinicia o cooldown de ataque para podermos dispará-lo
	lysia.last_attack_time = -9999.0
	
	# Registramos eventos de dano no EventBus
	watch_signals(EventBus)
	
	# Espera frames físicos para que a colisão do ataque básico possa ocorrer
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Processa a IA
	lysia._physics_process(0.016)
	
	# Verifica se ela realizou o ataque (sinal damage_applied deve ser emitido pelo player se atingido, ou pelo menos o cooldown de ataque atualizado)
	assert_gt(lysia.last_attack_time, 0.0, "Lysia deve ter disparado o ataque")
	
	# Limpeza
	sandbox.free()
