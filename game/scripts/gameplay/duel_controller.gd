# duel_controller.gd
# Controlador de cena para orquestrar duelos e evolução da rivalidade.
extends Node
class_name DuelController

var active_duel_id: String = ""
var last_winner: String = "N/A"
var rivalry_state: RivalryState
var skip_dialogue: bool = false
var _dialogue_active: bool = false
@export var next_scene_path: String = "res://scenes/levels/past_hub_stub.tscn"

func _ready() -> void:
	add_to_group("duel_controller")
	rivalry_state = RivalryState.new()
	
	if EventBus.has_signal("combatant_defeated"):
		EventBus.combatant_defeated.connect(_on_combatant_defeated)

func _input(event: InputEvent) -> void:
	if active_duel_id != "" or _dialogue_active:
		return
		
	if event.is_action_pressed("interact"):
		var players = get_tree().get_nodes_in_group("player")
		var rivals = get_tree().get_nodes_in_group("rivals")
		if players.size() > 0 and rivals.size() > 0:
			var player = players[0]
			var lysia = rivals[0]
			var dist = player.global_position.distance_to(lysia.global_position)
			print("[DuelController] Ação de interação recebida. Distância até Lysia: %.1fpx (Limite: 150px)" % dist)
			# Distância limite um pouco maior (150px) para facilitar a ativação manual
			if dist <= 150.0:
				start_duel("sandbox_duel")
			else:
				print("[DuelController] Kael está longe demais para iniciar o duelo.")

func start_duel(duel_id: String) -> void:
	if active_duel_id != "":
		return
		
	if not skip_dialogue:
		_show_pre_duel_dialogue(duel_id)
	else:
		_start_duel_real(duel_id)

func _start_duel_real(duel_id: String) -> void:
	active_duel_id = duel_id
	EventBus.duel_started.emit(duel_id)
	print("[DuelController] Duelo iniciado: ", duel_id)
	
	# Habilita a IA de Lysia
	var rivals = get_tree().get_nodes_in_group("rivals")
	if rivals.size() > 0:
		var lysia = rivals[0]
		if lysia.has_method("enable_ia"):
			lysia.enable_ia(true)

func end_duel(winner: String) -> void:
	if active_duel_id == "":
		return
		
	var old_duel_id = active_duel_id
	active_duel_id = ""
	last_winner = winner
	
	# Desabilita a IA de Lysia
	var rivals = get_tree().get_nodes_in_group("rivals")
	if rivals.size() > 0:
		var lysia = rivals[0]
		if lysia.has_method("enable_ia"):
			lysia.enable_ia(false)
			
	# Restaura o HP de ambos os combatentes
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		if player.get("combatant") != null:
			player.combatant.reset_to_full_health()
			
	if rivals.size() > 0:
		var lysia = rivals[0]
		if lysia.get("combatant") != null:
			lysia.combatant.reset_to_full_health()
			
	# Processa evolução de rivalidade e recompensas
	var reward_id = ""
	if winner == "kael":
		reward_id = "reward_lysia_defeated"
		var reward_granted = rivalry_state.grant_reward(reward_id)
		
		if rivalry_state.current_state == RivalryState.STATE_HOSTILE:
			rivalry_state.transition_to(RivalryState.STATE_COMPETITIVE)
			
		if not reward_granted:
			# Se já foi concedida nesta sessão, não repassa no evento
			reward_id = ""
			
	EventBus.duel_finished.emit(winner, reward_id)
	print("[DuelController] Duelo finalizado. Vencedor: %s, Recompensa: %s" % [winner, reward_id])

func _on_combatant_defeated(combatant_id: String) -> void:
	if active_duel_id == "":
		return
		
	var winner = "lysia" if combatant_id == "kael" else "kael"
	
	# Aguarda 1.5 segundos para a animação de derrota/deitado rodar na tela
	# e para que o jogador veja a vida zerada na HUD antes de curar/finalizar
	await get_tree().create_timer(1.5).timeout
	
	# Garante que o duelo ainda está ativo (não foi resetado/parado nesse intervalo)
	if active_duel_id != "":
		end_duel(winner)
		if not skip_dialogue:
			_show_post_duel_dialogue(winner)
		else:
			_trigger_temporal_incident()

func _show_dialogue(sequence: DialogueSequence) -> DialogueBox:
	var box_scene = load("res://scenes/ui/dialogue_box.tscn")
	if box_scene:
		var box = box_scene.instantiate()
		get_tree().root.add_child(box)
		box.start_dialogue(sequence)
		return box
	return null

func _show_pre_duel_dialogue(duel_id: String) -> void:
	_dialogue_active = true
	var l1 = DialogueLine.new("lysia", "Então você chegou, aprendiz.")
	var l2 = DialogueLine.new("kael", "Só espero conseguir acompanhar sua lança.")
	var l3 = DialogueLine.new("lysia", "Tente não culpar o juiz quando perder.")
	var seq = DialogueSequence.new([l1, l2, l3], "pre_duel")
	
	var box = _show_dialogue(seq)
	if box:
		box.dialogue_completed.connect(func():
			_dialogue_active = false
			_start_duel_real(duel_id)
		)
	else:
		_dialogue_active = false
		_start_duel_real(duel_id)

func _show_post_duel_dialogue(winner: String) -> void:
	_dialogue_active = true
	var l1: DialogueLine
	var l2: DialogueLine
	var l3 = DialogueLine.new("narrator", "Por um instante, as luzes do festival tremulam em tons impossíveis.")
	
	if winner == "kael":
		l1 = DialogueLine.new("lysia", "Hmph. Foi por pouco.")
		l2 = DialogueLine.new("kael", "Foi um bom duelo.")
	else:
		l1 = DialogueLine.new("lysia", "Eu disse que você ainda não estava pronto.")
		l2 = DialogueLine.new("kael", "Certo... preciso treinar mais.")
		
	var seq = DialogueSequence.new([l1, l2, l3], "post_duel")
	var box = _show_dialogue(seq)
	if box:
		box.dialogue_completed.connect(func():
			_dialogue_active = false
			_trigger_temporal_incident()
		)
	else:
		_dialogue_active = false
		_trigger_temporal_incident()

func _trigger_temporal_incident() -> void:
	_dialogue_active = true
	if not skip_dialogue:
		var l1 = DialogueLine.new("narrator", "As luzes tremem outra vez.")
		var l2 = DialogueLine.new("narrator", "Por um instante, o festival parece... antigo.")
		var l3 = DialogueLine.new("kael", "Lysia, você viu isso?")
		var l4 = DialogueLine.new("lysia", "Vi. E não gostei.")
		var seq = DialogueSequence.new([l1, l2, l3, l4], "temporal_incident")
		
		var box = _show_dialogue(seq)
		if box:
			box.dialogue_completed.connect(func():
				_run_incident_effects()
			)
		else:
			_run_incident_effects()
	else:
		_run_incident_effects()

func _run_incident_effects() -> void:
	var canvas = CanvasLayer.new()
	canvas.layer = 100 # Garante topo absoluto
	
	var flash_rect = ColorRect.new()
	flash_rect.color = Color(0.5, 0.0, 0.9, 0.0) # Violeta/roxo elétrico para o flash temporal
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(flash_rect)
	
	var fade_rect = ColorRect.new()
	fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(fade_rect)
	
	get_tree().root.add_child(canvas)
	
	# Tenta encontrar a Camera2D para aplicar tremor
	var camera: Camera2D = null
	var cameras = get_tree().get_nodes_in_group("camera")
	if cameras.size() > 0:
		camera = cameras[0] as Camera2D
	else:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			for child in players[0].get_children():
				if child is Camera2D:
					camera = child
					break
	
	var original_offset = Vector2.ZERO
	if camera:
		original_offset = camera.offset
		
	var tween = canvas.create_tween()
	
	# Efeito de flash temporal (subida rápida e queda gradual)
	tween.tween_property(flash_rect, "color:a", 0.7, 0.15)
	
	# Tremor da câmera durante a perturbação
	if camera:
		for i in range(8):
			var shake_offset = Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))
			tween.tween_property(camera, "offset", shake_offset, 0.05)
		tween.tween_property(camera, "offset", original_offset, 0.05)
	
	# Fade-to-black e desvanecimento do flash
	tween.tween_property(flash_rect, "color:a", 0.0, 0.3)
	tween.parallel().tween_property(fade_rect, "color:a", 1.0, 0.5)
	
	# Finalização e transição de cena
	var path = next_scene_path
	var self_weak = weakref(self)
	tween.tween_callback(func():
		var controller = self_weak.get_ref()
		if controller:
			controller._dialogue_active = false
		EventBus.temporal_incident_triggered.emit()
		if path != "":
			var tree = Engine.get_main_loop() as SceneTree
			if tree:
				tree.change_scene_to_file(path)
		canvas.queue_free()
	)

