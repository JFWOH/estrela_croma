# lysia_rival_controller.gd
# Lógica da IA determinística simples e física da rival Lysia (rivalry_contract).
extends CharacterBody2D
class_name LysiaRivalController

const SPEED = 120.0
const ATTACK_COOLDOWN = 1.5

var combatant: Combatant
var is_ia_enabled: bool = false
var last_attack_time: float = -9999.0
var _is_dying: bool = false
var _is_in_dialogue: bool = false

@onready var hitboxes_pivot: Node2D = $HitboxesPivot
@onready var basic_attack_hitbox: Area2D = $HitboxesPivot/BasicAttackHitbox
@onready var hurtbox: Area2D = $Hurtbox

var _player: CharacterBody2D = null

var _interaction_label: Label = null

func _ready() -> void:
	combatant = Combatant.new("lysia", 80.0, 0.4)
	is_ia_enabled = false
	
	# Adiciona ao grupo correspondente para que possa ser filtrada em queries de combate
	add_to_group("rivals")
	
	call_deferred("_find_player")
	if EventBus.has_signal("combatant_defeated"):
		EventBus.combatant_defeated.connect(_on_combatant_defeated)
	if EventBus.has_signal("dialogue_started"):
		EventBus.dialogue_started.connect(_on_dialogue_started)
	if EventBus.has_signal("dialogue_finished"):
		EventBus.dialogue_finished.connect(_on_dialogue_finished)
	
	# Cria label indicativo flutuante acima de Lysia para interatividade
	_interaction_label = Label.new()
	_interaction_label.text = "[E] Duelar"
	_interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interaction_label.add_theme_color_override("font_color", Color.YELLOW)
	_interaction_label.add_theme_font_size_override("font_size", 14)
	_interaction_label.position = Vector2(-50, -60)
	_interaction_label.size = Vector2(100, 20)
	_interaction_label.visible = false
	add_child(_interaction_label)

func _find_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		_player = players[0]

func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	
	# Restaura os visuais se a rival foi restaurada externamente
				
	# Atualiza a visibilidade do label de interação
	if is_instance_valid(_interaction_label):
		var show_label = false
		if not combatant.is_defeated and is_instance_valid(_player) and not _is_in_dialogue:
			var ctrl = get_tree().get_first_node_in_group("duel_controller")
			if ctrl and ctrl.active_duel_id == "":
				var dist = global_position.distance_to(_player.global_position)
				if dist <= 150.0:
					show_label = true
		_interaction_label.visible = show_label
				
	if is_ia_enabled and is_instance_valid(_player) and not combatant.is_defeated and not _is_dying and not _is_in_dialogue:
		_process_ia(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		
	move_and_slide()

func _process_ia(_delta: float) -> void:
	var diff_x = _player.global_position.x - global_position.x
	var distance_x = absf(diff_x)
	var dir = 1.0 if diff_x > 0 else -1.0
	
	# Virar em direção ao player
	if dir > 0:
		hitboxes_pivot.scale.x = 1.0
	else:
		hitboxes_pivot.scale.x = -1.0
		
	# 1. Ataque se perto e fora de cooldown
	if distance_x < 80.0:
		velocity.x = 0.0
		var current_time = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= ATTACK_COOLDOWN:
			_perform_attack(current_time)
	# 2. Movimentação se fora do alcance de ataque
	else:
		velocity.x = dir * SPEED

func _perform_attack(current_time: float) -> void:
	last_attack_time = current_time
	print("[Lysia] Atacando o player. Posição Lysia: ", global_position)
	print("[Lysia] Posição global da Hitbox: ", basic_attack_hitbox.global_position)
	print("[Lysia] Escala pivot: ", hitboxes_pivot.scale)
	print("[Lysia] Overlapping areas na hitbox: ", basic_attack_hitbox.get_overlapping_areas())
	_spawn_slash_visual()
	
	var result = ActionResolver.resolve_basic_attack(self, "player", basic_attack_hitbox, current_time)
	print("[Lysia] Resultado do ataque: success=", result.success, " hit=", result.hit, " error=", result.error_code, " dist=", result.distance)
	if result.success and result.hit:
		print("[Lysia] Acertou o player!")

func enable_ia(enabled: bool) -> void:
	is_ia_enabled = enabled
	if not enabled:
		velocity.x = 0.0

func apply_damage(event: DamageEvent, current_time: float) -> void:
	if _is_dying or combatant.is_defeated:
		return
	if combatant.take_damage(event, current_time):
		_flash_effect()

func _flash_effect() -> void:
	var poly = get_node_or_null("Polygon2D")
	if not poly:
		return
	poly.color = Color.WHITE
	poly.scale = Vector2(1.15, 1.15)
	
	var tween = create_tween()
	tween.tween_property(poly, "scale", Vector2(1.0, 1.0), 0.1)
	tween.parallel().tween_property(poly, "color", Color(0.6, 0.1, 0.8, 1), 0.15) # Retorna ao roxo de Lysia

func _on_combatant_defeated(combatant_id: String) -> void:
	if combatant_id == "lysia":
		_trigger_defeat_sequence()

func _trigger_defeat_sequence() -> void:
	_is_dying = true
	var poly = get_node_or_null("Polygon2D")
	if poly:
		var tween = create_tween()
		tween.tween_property(poly, "rotation_degrees", -90.0, 0.25)
		tween.parallel().tween_property(poly, "color", Color(0.3, 0.3, 0.35, 1), 0.25)
	
	await get_tree().create_timer(1.5).timeout
	
	_is_dying = false
	if is_instance_valid(self) and not combatant.is_defeated:
		if poly:
			poly.rotation_degrees = 0.0
			poly.color = Color(0.6, 0.1, 0.8, 1)

func _spawn_slash_visual() -> void:
	var slash = Polygon2D.new()
	var dir = hitboxes_pivot.scale.x
	
	var points = PackedVector2Array([
		Vector2(0, -25),
		Vector2(dir * 15, -20),
		Vector2(dir * 35, -10),
		Vector2(dir * 45, 0),
		Vector2(dir * 35, 10),
		Vector2(dir * 15, 20),
		Vector2(0, 25),
		Vector2(dir * 10, 15),
		Vector2(dir * 25, 0),
		Vector2(dir * 10, -15)
	])
	
	slash.polygon = points
	slash.color = Color(1.0, 1.0, 1.0, 0.9)
	add_child(slash)
	
	var tween = create_tween()
	tween.tween_property(slash, "scale", Vector2(1.2, 1.2), 0.15)
	tween.parallel().tween_property(slash, "color", Color(0.8, 0.1, 0.9, 0.0), 0.15) # Termina em roxo/violeta transparente
	tween.tween_callback(slash.queue_free)

func _on_dialogue_started(_seq_id: String) -> void:
	_is_in_dialogue = true
	velocity.x = 0.0

func _on_dialogue_finished(_seq_id: String) -> void:
	_is_in_dialogue = false
