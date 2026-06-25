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
	controller.skip_dialogue = true
	controller.next_scene_path = ""
	var overlay = sandbox.get_node("DebugOverlay")
	
	assert_not_null(player, "Player deve existir")
	assert_not_null(lysia, "Lysia deve existir")
	assert_not_null(controller, "DuelController deve existir")
	assert_not_null(overlay, "DebugOverlay deve existir")
	
	# Valida a presença da Hurtbox estática pré-instanciada na cena player.tscn
	var raw_player = load("res://scenes/characters/player.tscn").instantiate()
	var static_hurtbox = raw_player.get_node_or_null("Hurtbox")
	assert_not_null(static_hurtbox, "O player.tscn deve conter um nó estático Hurtbox pré-configurado")
	raw_player.free()
	
	watch_signals(EventBus)
	
	# Posição inicial segura
	assert_eq(lysia.position, Vector2(1000, 628), "Lysia deve ser instanciada na posição correta")
	
	# 1. Prompt de duelo existe e inicia invisível
	var label = lysia.get("_interaction_label")
	assert_not_null(label, "O prompt de interação acima de Lysia deve existir")
	assert_false(label.visible, "O prompt de interação deve iniciar invisível")
	
	# 2. DebugOverlay inicia Lysia HP como N/A
	var rival_hp_label = overlay.get("rival_hp_label")
	assert_not_null(rival_hp_label, "O label de HP de Lysia no HUD deve existir")
	assert_true(rival_hp_label.text.contains("Lysia HP: N/A"), "O HUD deve iniciar exibindo HP de Lysia como N/A")
	
	# IA deve iniciar desabilitada
	assert_false(lysia.is_ia_enabled, "A IA de Lysia deve iniciar desabilitada")
	
	# 3. Prompt aparece quando Kael está dentro do raio de interação (<= 150px)
	# Coloca o player a 100px de Lysia
	player.global_position = lysia.global_position - Vector2(100, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_true(label.visible, "O prompt deve ficar visível quando Kael estiver perto")
	
	# 4. Prompt some quando Kael se afasta (> 150px)
	player.global_position = lysia.global_position - Vector2(200, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_false(label.visible, "O prompt deve sumir quando Kael se afastar")
	
	# Coloca de volta perto para iniciar o duelo
	player.global_position = lysia.global_position - Vector2(100, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_true(label.visible, "O prompt deve ficar visível novamente para duelo")
	
	# 5. Início do duelo via interact
	# Simula o pressionar da ação "interact"
	var interact_event = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	
	controller._input(interact_event)
	
	assert_eq(controller.active_duel_id, "sandbox_duel", "Duelo deve iniciar com ID 'sandbox_duel'")
	assert_true(lysia.is_ia_enabled, "A IA de Lysia deve ser habilitada ao iniciar o duelo")
	
	# 6. Prompt some quando duelo inicia
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_false(label.visible, "O prompt deve sumir assim que o duelo iniciar")
	
	# 7. DebugOverlay mostra HP de Lysia durante o duelo
	# Como o HP padrão de Lysia é 80, e o duelo iniciou:
	# O HUD deve atualizar para mostrar a vida ativa
	assert_true(rival_hp_label.text.contains("Lysia HP: 80.0"), "O HUD deve mostrar o HP ativo de Lysia durante o duelo")
	
	# 8. IA de Lysia se move quando distante (> 120px)
	# Movemos o player para 200px de distância de Lysia
	player.global_position = lysia.global_position - Vector2(200, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_lt(lysia.velocity.x, 0.0, "Lysia deve mover-se para a esquerda em direção ao player se longe")
	
	# 8b. IA de Lysia mantém perseguição a 100px (antiga zona cega de 80-120px)
	player.global_position = lysia.global_position - Vector2(100, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	assert_lt(lysia.velocity.x, 0.0, "Lysia deve manter velocidade para a esquerda em direção ao player a 100px de distância")
	
	# Verifica que ela de fato se aproxima fisicamente de Kael
	var initial_x = lysia.global_position.x
	for i in range(5):
		await get_tree().physics_frame
	assert_lt(lysia.global_position.x, initial_x, "Lysia deve se aproximar horizontalmente de Kael após alguns frames de física")
	
	# 9. IA de Lysia ataca quando próxima e cooldown permite
	# Posicionamos o player a 50px de Lysia (dentro do alcance de 80px)
	player.global_position = lysia.global_position - Vector2(50, 0)
	
	# Reinicia o cooldown de ataque para podermos dispará-lo
	lysia.last_attack_time = -9999.0
	
	# Registramos o HP inicial do Player Kael
	var initial_player_hp = player.combatant.hp
	assert_eq(initial_player_hp, 100.0, "Player Kael deve iniciar com 100 HP")
	
	# Aguardamos frames físicos para que a física atualize as posições e o ciclo de física processe a IA e o ataque
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Verifica se ela realizou o ataque
	assert_gt(lysia.last_attack_time, 0.0, "Lysia deve ter disparado o ataque")
	
	# Verifica que Kael sofreu dano real do ataque de Lysia
	assert_eq(player.combatant.hp, 90.0, "O HP de Kael deve ser reduzido de 100.0 para 90.0 pelo ataque de Lysia")
	
	# Verifica que Lysia não sofreu dano
	assert_eq(lysia.combatant.hp, 80.0, "Lysia não deve causar dano em si mesma durante o ataque")
	
	# 10. Prompt some quando Lysia é derrotada
	# Simula dano fatal na Lysia
	var damage_ev = DamageEvent.new("kael", "lysia", 100.0, "none", Vector2.ZERO)
	lysia.apply_damage(damage_ev, Time.get_ticks_msec() / 1000.0)
	
	# Valida a emissão do sinal de derrota pelo EventBus
	assert_signal_emitted_with_parameters(EventBus, "combatant_defeated", ["lysia"])
	
	# Aguarda o atraso de finalização de duelo e os efeitos do incidente (1.5s + 1.05s + margem)
	await get_tree().create_timer(2.7).timeout
	
	# Como Lysia foi derrotada, o duelo finalizou e ela foi restaurada
	# E como Kael continua perto dela (50px), o prompt de interação deve reaparecer
	assert_true(label.visible, "O prompt de interação deve reaparecer após o duelo finalizar se Kael estiver perto")
	assert_true(rival_hp_label.text.contains("Lysia HP: 80.0"), "O HUD deve mostrar HP restaurado de Lysia após o duelo")
	
	# Verifica que o last_event_label do overlay registrou a derrota
	var last_event_label = overlay.get("last_event_label")
	assert_not_null(last_event_label, "Last event label deve existir no HUD")
	assert_true(last_event_label.text.contains("lysia") and last_event_label.text.contains("derrotado"), "O overlay deve exibir a mensagem de derrota no log de eventos")
	
	# --- FASE 11: Duelo secundário e derrota de Kael ---
	watch_signals(EventBus)
	
	# Simula o pressionar da ação "interact" para começar um novo duelo
	var interact_event2 = InputEventAction.new()
	interact_event2.action = "interact"
	interact_event2.pressed = true
	controller._input(interact_event2)
	
	assert_eq(controller.active_duel_id, "sandbox_duel", "Duelo deve reiniciar com ID 'sandbox_duel'")
	
	# Simula dano fatal sofrido por Kael (HP atual: 100.0 pós-restauro no final do duelo anterior)
	var player_damage_ev = DamageEvent.new("lysia", "kael", 100.0, "none", Vector2.ZERO)
	player.apply_damage(player_damage_ev, Time.get_ticks_msec() / 1000.0)
	
	# Valida a emissão do sinal de derrota do player pelo EventBus
	assert_signal_emitted_with_parameters(EventBus, "combatant_defeated", ["kael"])
	
	# Aguarda a assincronicidade da derrota e os efeitos do incidente (1.5s + 1.05s + margem)
	await get_tree().create_timer(2.7).timeout
	
	# Como Kael foi derrotado, o duelo finalizou, Lysia foi declarada vencedora e ambos os HPs foram resetados
	assert_eq(controller.active_duel_id, "", "O duelo deve estar inativo após a derrota de Kael")
	assert_eq(controller.last_winner, "lysia", "O vencedor do duelo deve ser registrado como 'lysia'")
	assert_eq(player.combatant.hp, 100.0, "O HP de Kael deve ser totalmente restaurado após o duelo")
	assert_eq(lysia.combatant.hp, 80.0, "O HP de Lysia deve ser restaurado ao final do duelo")
	assert_true(label.visible, "O prompt de interação deve continuar visível para um novo desafio")
	
	# Limpeza
	sandbox.free()

func test_natural_chase_and_attack_sandbox() -> void:
	var scene_resource = load("res://scenes/core/playable_sandbox.tscn")
	assert_not_null(scene_resource, "A cena sandbox deve ser carregável")
	
	var sandbox = scene_resource.instantiate()
	get_tree().root.add_child(sandbox)
	
	var player = sandbox.get_node("Player")
	var lysia = sandbox.get_node("LysiaRival")
	var controller = sandbox.get_node("DuelController")
	controller.skip_dialogue = true
	controller.next_scene_path = ""
	
	# Colocamos o player e Lysia na arena de duelo
	# Lysia começa em 1000. Colocamos o player a 120px à esquerda de Lysia
	player.global_position = Vector2(880, 628)
	lysia.global_position = Vector2(1000, 628)
	
	# Inicia o duelo
	controller.start_duel("sandbox_duel")
	assert_true(lysia.is_ia_enabled, "A IA de Lysia deve ser habilitada")
	
	# Reinicia o cooldown de ataque para podermos dispará-lo imediatamente quando perto
	lysia.last_attack_time = -9999.0
	
	# Registramos o HP inicial do Player Kael
	assert_eq(player.combatant.hp, 100.0, "Player Kael deve iniciar com 100 HP")
	
	# Deixamos a física rodar por vários frames para que Lysia ande, colida com o player e atace naturalmente
	# Lysia anda a 120px/s, o que dá cerca de 2px por frame a 60fps.
	# A distância inicial é 120px. Ela deve se aproximar para < 80px em cerca de 20-25 frames.
	# Vamos rodar por 45 frames de física para garantir.
	for i in range(45):
		await get_tree().physics_frame
		
	# Verifica que ela realizou o ataque naturalmente
	assert_gt(lysia.last_attack_time, 0.0, "Lysia deve ter disparado o ataque de forma natural")
	
	# Verifica se Kael sofreu dano real
	assert_eq(player.combatant.hp, 90.0, "O HP de Kael deve ser reduzido para 90.0 pelo ataque natural de Lysia")
	
	# Limpeza
	sandbox.free()

