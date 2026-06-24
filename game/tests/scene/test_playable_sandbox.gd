# test_playable_sandbox.gd
# Teste automatizado de cena para a Playable Sandbox.
extends GutTest

func test_sandbox_scene_compiles_and_instantiates() -> void:
	var scene_resource = load("res://scenes/core/playable_sandbox.tscn")
	assert_not_null(scene_resource, "Cena Playable Sandbox deve carregar sem erros")
	
	var sandbox_instance = scene_resource.instantiate()
	assert_not_null(sandbox_instance, "A cena Sandbox deve poder ser instanciada")
	
	# Valida a presença dos atores principais na hierarquia da cena
	var player_node = sandbox_instance.get_node_or_null("Player")
	assert_not_null(player_node, "O nó 'Player' deve estar presente na cena")
	assert_true(player_node.is_in_group("player"), "O nó Player deve pertencer ao grupo 'player'")
	
	var dummy_node = sandbox_instance.get_node_or_null("DummyTarget")
	assert_not_null(dummy_node, "O nó 'DummyTarget' deve estar presente na cena")
	assert_true(dummy_node.is_in_group("dummies"), "O nó DummyTarget deve pertencer ao grupo 'dummies'")
	
	var overlay_node = sandbox_instance.get_node_or_null("DebugOverlay")
	assert_not_null(overlay_node, "O nó 'DebugOverlay' deve estar presente na cena")
	
	var duel_node = sandbox_instance.get_node_or_null("DuelController")
	assert_not_null(duel_node, "O nó 'DuelController' deve estar presente na cena")
	
	var lysia_node = sandbox_instance.get_node_or_null("LysiaRival")
	assert_not_null(lysia_node, "O nó 'LysiaRival' deve estar presente na cena")
	
	# Libera a cena instanciada da memória
	sandbox_instance.free()

func test_pause_toggles_tree_paused() -> void:
	var scene_resource = load("res://scenes/core/playable_sandbox.tscn")
	var sandbox_instance = scene_resource.instantiate()
	
	# Adiciona ao root da árvore para poder acessar get_tree() com segurança
	get_tree().root.add_child(sandbox_instance)
	
	var overlay = sandbox_instance.get_node_or_null("DebugOverlay")
	assert_not_null(overlay, "DebugOverlay deve existir na cena")
	
	# Estado inicial: Despausado
	get_tree().paused = false
	assert_false(get_tree().paused)
	
	# Simula disparo do evento de pausa
	var pause_event = InputEventAction.new()
	pause_event.action = "pause"
	pause_event.pressed = true
	
	# Envia diretamente ao tratamento do Overlay
	overlay._input(pause_event)
	assert_true(get_tree().paused, "O SceneTree deve ficar pausado ao pressionar a ação de pausa")
	assert_eq(overlay.pause_label.text, "ESTADO: PAUSADO (Pressione ESC ou P para continuar)")
	
	# Envia novamente para desfazer a pausa
	overlay._input(pause_event)
	assert_false(get_tree().paused, "O SceneTree deve retomar ao despausar")
	assert_eq(overlay.pause_label.text, "ESTADO: RODANDO")
	
	# Limpeza
	sandbox_instance.free()

func test_sandbox_physics_interactions() -> void:
	var scene_resource = load("res://scenes/core/playable_sandbox.tscn")
	var sandbox_instance = scene_resource.instantiate()
	get_tree().root.add_child(sandbox_instance)
	
	var player = sandbox_instance.get_node("Player")
	var dummy = sandbox_instance.get_node("DummyTarget")
	
	# Posiciona o jogador próximo ao alvo de treino para sobrepor a hitbox/hurtbox
	player.global_position = dummy.global_position - Vector2(30, 0)
	
	# Aguarda dois frames físicos para que a colisão seja detectada no PhysicsServer
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Simula ataque básico
	player._perform_basic_attack()
	assert_eq(dummy.combatant.hp, 40.0, "O DummyTarget deve receber 10 de dano físico e ficar com 40 HP")
	
	# Aguarda a expiração dos iframes (iframe dura 0.5s) com margem de segurança
	await get_tree().create_timer(0.8).timeout
	
	# Simula habilidade Coral/Fogo (15 de dano elemental)
	player._perform_fire_ability()
	assert_eq(dummy.combatant.hp, 25.0, "O DummyTarget deve receber 15 de dano elemental e ficar com 25 HP")
	
	# Teste de iframe: ataque básico imediato não deve causar dano devido ao iframe do Dummy (0.5s)
	player._perform_basic_attack()
	assert_eq(dummy.combatant.hp, 25.0, "Dano imediato deve ser ignorado devido aos iframes do DummyTarget")
	
	# Limpeza
	sandbox_instance.free()
