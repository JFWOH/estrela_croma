# debug_overlay.gd
# HUD de diagnóstico e depuração em tempo real para a sandbox.
extends CanvasLayer

@onready var hp_label: Label = $Panel/VBoxContainer/HPLabel
@onready var cooldown_label: Label = $Panel/VBoxContainer/CooldownLabel
@onready var last_event_label: Label = $Panel/VBoxContainer/LastEventLabel

var _player: Node2D = null
var _dummy: Node2D = null
var _rival: Node2D = null
var pause_label: Label = null
var temporal_label: Label = null
var rivalry_label: Label = null
var duel_label: Label = null
var winner_label: Label = null
var rival_hp_label: Label = null
var player_hp_label: Label = null

# --- SISTEMA DE PAUSA TEMPORÁRIO (SANDBOX) ---
# Nota: Implementado no DebugOverlay para a Sandbox 0.1 como solução temporária.
# Futuramente deve ser movido para PauseController ou GameStateController.
func _ready() -> void:
	# Define process_mode como Always para continuar rodando e processando inputs durante a pausa
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Estilização da HUD de diagnóstico (glassmorphism/minimalista)
	var panel = get_node_or_null("Panel")
	if panel:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.04, 0.04, 0.06, 0.8) # Fundo escuro translúcido
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		style.border_color = Color(0.3, 0.3, 0.4, 0.4) # Borda suave
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		panel.add_theme_stylebox_override("panel", style)
		
		# Ajusta as margens e dimensões para menor intrusão
		panel.offset_left = 20
		panel.offset_top = 20
		panel.offset_right = 380
		panel.offset_bottom = 280
	
	# Associa aos sinais de escuta globais no EventBus
	EventBus.damage_applied.connect(_on_damage_applied)
	EventBus.combatant_defeated.connect(_on_combatant_defeated)
	EventBus.ability_unlocked.connect(_on_ability_unlocked)
	if EventBus.has_signal("duel_finished"):
		EventBus.duel_finished.connect(_on_duel_finished)
	
	# Cria dinamicamente o label de pausa no container para manter o tscn limpo
	pause_label = Label.new()
	pause_label.text = "ESTADO: RODANDO"
	pause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_label.add_theme_color_override("font_color", Color.YELLOW)
	$Panel/VBoxContainer.add_child(pause_label)
	
	# Cria dinamicamente o label de camada temporal no container
	temporal_label = Label.new()
	temporal_label.text = "CAMADA: PRESENT_ECHO"
	temporal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	temporal_label.add_theme_color_override("font_color", Color.CYAN)
	$Panel/VBoxContainer.add_child(temporal_label)
	
	# Cria dinamicamente labels de duelo e rivalidade
	rivalry_label = Label.new()
	rivalry_label.text = "RIVALIDADE: HOSTILE"
	rivalry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rivalry_label.add_theme_color_override("font_color", Color.MEDIUM_PURPLE)
	$Panel/VBoxContainer.add_child(rivalry_label)
	
	duel_label = Label.new()
	duel_label.text = "DUELO ATIVO: N/A"
	duel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	duel_label.add_theme_color_override("font_color", Color.CORAL)
	$Panel/VBoxContainer.add_child(duel_label)
	
	winner_label = Label.new()
	winner_label.text = "VENCEDOR ÚLTIMO DUELO: N/A"
	winner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	winner_label.add_theme_color_override("font_color", Color.GREEN_YELLOW)
	$Panel/VBoxContainer.add_child(winner_label)
	
	# Escuta novos sinais do EventBus
	EventBus.temporal_layer_changed.connect(_on_temporal_layer_changed)
	EventBus.player_temporal_fallback.connect(_on_player_temporal_fallback)
	
	# Cria dinamicamente o label de HP de Lysia no container
	rival_hp_label = Label.new()
	rival_hp_label.text = "Lysia HP: N/A"
	rival_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rival_hp_label.add_theme_color_override("font_color", Color.VIOLET)
	$Panel/VBoxContainer.add_child(rival_hp_label)
	
	# Cria dinamicamente o label de HP de Kael no container
	player_hp_label = Label.new()
	player_hp_label.text = "Kael HP: N/A"
	player_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_hp_label.add_theme_color_override("font_color", Color.DEEP_SKY_BLUE)
	$Panel/VBoxContainer.add_child(player_hp_label)
	
	# Busca referências no próximo frame
	call_deferred("_find_nodes")

func _find_nodes() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		_player = players[0]
		if _player.has_signal("debug_message_emitted"):
			_player.debug_message_emitted.connect(_on_debug_message_emitted)
		
	var dummies = get_tree().get_nodes_in_group("dummies")
	if dummies.size() > 0:
		_dummy = dummies[0]
		
	var rivals = get_tree().get_nodes_in_group("rivals")
	if rivals.size() > 0:
		_rival = rivals[0]

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		var is_paused = !get_tree().paused
		get_tree().paused = is_paused
		_update_pause_display(is_paused)

func _update_pause_display(paused: bool) -> void:
	if pause_label:
		if paused:
			pause_label.text = "ESTADO: PAUSADO (Pressione ESC ou P para continuar)"
			pause_label.add_theme_color_override("font_color", Color.RED)
		else:
			pause_label.text = "ESTADO: RODANDO"
			pause_label.add_theme_color_override("font_color", Color.YELLOW)

func _process(_delta: float) -> void:
	_update_hp_display()
	_update_cooldown_display()
	_update_temporal_display()
	_update_rivalry_display()

func _update_rivalry_display() -> void:
	var ctrl = get_tree().get_first_node_in_group("duel_controller")
	if ctrl:
		if rivalry_label and ctrl.rivalry_state:
			rivalry_label.text = "RIVALIDADE: %s" % ctrl.rivalry_state.current_state.to_upper()
		if duel_label:
			duel_label.text = "DUELO ATIVO: %s" % ("N/A" if ctrl.active_duel_id == "" else ctrl.active_duel_id)
		if winner_label:
			winner_label.text = "VENCEDOR ÚLTIMO DUELO: %s" % ctrl.last_winner.to_upper()

func _update_hp_display() -> void:
	if not hp_label:
		return
	if is_instance_valid(_dummy) and _dummy.get("combatant") != null:
		var combatant = _dummy.combatant
		var status = "DERROTADO" if combatant.is_defeated else "VIVO"
		hp_label.text = "Dummy HP: %.1f / %.1f [%s]" % [combatant.hp, combatant.max_hp, status]
	else:
		hp_label.text = "Dummy HP: N/A"
		
	if not rival_hp_label:
		return
	if is_instance_valid(_rival) and _rival.get("combatant") != null:
		var combatant = _rival.combatant
		var status = "DERROTADO" if combatant.is_defeated else "VIVO"
		rival_hp_label.text = "Lysia HP: %.1f / %.1f [%s]" % [combatant.hp, combatant.max_hp, status]
	else:
		rival_hp_label.text = "Lysia HP: N/A"
		
	if not player_hp_label:
		return
	if is_instance_valid(_player) and _player.get("combatant") != null:
		var combatant = _player.combatant
		var status = "DERROTADO" if combatant.is_defeated else "VIVO"
		player_hp_label.text = "Kael HP: %.1f / %.1f [%s]" % [combatant.hp, combatant.max_hp, status]
	else:
		player_hp_label.text = "Kael HP: N/A"

func _update_cooldown_display() -> void:
	if not cooldown_label:
		return
	if is_instance_valid(_player) and _player.get("progression") != null:
		var progression = _player.progression
		if progression.abilities.has("coral_fire"):
			var ability = progression.abilities["coral_fire"]
			var current_time = Time.get_ticks_msec() / 1000.0
			if ability.can_use(current_time):
				cooldown_label.text = "Habilidade Coral/Fogo: PRONTA (Pressione K ou X)"
			else:
				var time_left = maxf(0.0, ability.cooldown - (current_time - ability.last_used_time))
				cooldown_label.text = "Habilidade Coral/Fogo: Recarregando... (%.1fs)" % time_left
	else:
		cooldown_label.text = "Habilidade Coral/Fogo: N/A"

func _on_damage_applied(source: String, target: String, amount: float, element: String, _kb: Vector2, _crit: bool) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: %s causou %.1f de dano (%s) em %s" % [source, amount, element, target]

func _on_combatant_defeated(combatant_id: String) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: Combatente '%s' foi derrotado!" % combatant_id

func _on_ability_unlocked(ability_id: String) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: Habilidade '%s' foi desbloqueada!" % ability_id

func _on_debug_message_emitted(msg: String) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: %s" % msg

func _update_temporal_display() -> void:
	if temporal_label and has_node("/root/TemporalLayerController"):
		var controller = get_node("/root/TemporalLayerController")
		temporal_label.text = "CAMADA: %s" % controller.get_layer_string().to_upper()

func _on_temporal_layer_changed(new_layer: String) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: Camada alterada para '%s'" % new_layer

func _on_player_temporal_fallback(fallback_pos: Vector2) -> void:
	if last_event_label:
		last_event_label.text = "Último Evento: Player reposicionado para %.1f, %.1f (Fallback)" % [fallback_pos.x, fallback_pos.y]

func _on_duel_finished(winner: String, reward_id: String) -> void:
	var banner = PanelContainer.new()
	banner.custom_minimum_size = Vector2(400, 150)
	
	# Centraliza na tela de 1280x720 usando anchors e pivots
	banner.anchors_preset = Control.PRESET_CENTER
	banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	
	# Estilo Glassmorphism Premium
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.06, 0.08, 0.9)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.85, 0.65, 0.25, 0.8) if winner == "kael" else Color(0.6, 0.1, 0.8, 0.8)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	banner.add_theme_stylebox_override("panel", style)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	banner.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 24)
	if winner == "kael":
		title_lbl.text = "VITÓRIA!"
		title_lbl.add_theme_color_override("font_color", Color.GOLD)
	else:
		title_lbl.text = "DERROTA"
		title_lbl.add_theme_color_override("font_color", Color.VIOLET)
	vbox.add_child(title_lbl)
	
	var desc_lbl = Label.new()
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.add_theme_font_size_override("font_size", 16)
	desc_lbl.text = "Vencedor do Duelo: %s" % winner.to_upper()
	vbox.add_child(desc_lbl)
	
	if reward_id != "":
		var reward_lbl = Label.new()
		reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reward_lbl.add_theme_font_size_override("font_size", 14)
		reward_lbl.text = "Recompensa: %s" % reward_id
		reward_lbl.add_theme_color_override("font_color", Color.GREEN_YELLOW)
		vbox.add_child(reward_lbl)
		
	add_child(banner)
	
	# Ajusta pivot para animação de escala a partir do centro
	banner.pivot_offset = Vector2(200, 75)
	banner.scale = Vector2(0.5, 0.5)
	banner.modulate.a = 0.0
	
	# Animação premium de entrada e saída
	var tween = create_tween()
	# Surge
	tween.tween_property(banner, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(banner, "modulate:a", 1.0, 0.2)
	# Espera
	tween.tween_interval(2.5)
	# Desaparece
	tween.tween_property(banner, "scale", Vector2(0.8, 0.8), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(banner, "modulate:a", 0.0, 0.2)
	# Limpa
	tween.tween_callback(banner.queue_free)
