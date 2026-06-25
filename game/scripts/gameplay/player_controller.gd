# player_controller.gd
# Orquestrador lógico do Player (Kael).
extends CharacterBody2D

signal debug_message_emitted(msg: String)

const SPEED = 300.0
const JUMP_VELOCITY = -500.0
const GRAVITY = 1500.0

var progression: ProgressionManager
var combatant: Combatant
var facing_right: bool = true
var last_safe_position: Vector2 = Vector2.ZERO
var _check_temporal_collision: bool = false
var _physics_freeze_frames: int = 0
var _is_dying: bool = false
var _is_in_dialogue: bool = false

@onready var hitboxes_pivot: Node2D = $HitboxesPivot
@onready var basic_attack_hitbox: Area2D = $HitboxesPivot/BasicAttackHitbox
@onready var fire_ability_hitbox: Area2D = $HitboxesPivot/FireAbilityHitbox

func _ready() -> void:
	# Inicializa dados de domínio
	progression = ProgressionManager.new()
	combatant = Combatant.new("kael", 100.0, 0.5)
	
	add_to_group("player")
	
	# Desbloqueio explícito da habilidade Coral/Fogo para a sandbox
	# Conforme diretriz 3, isso é local e não altera contratos globais
	if progression.abilities.has("coral_fire"):
		progression.abilities["coral_fire"].unlocked = true
	
	if has_node("Hurtbox"):
		$Hurtbox.combatant_owner = self
	
	last_safe_position = global_position
	EventBus.temporal_layer_changed.connect(_on_temporal_layer_changed)
	if EventBus.has_signal("combatant_defeated"):
		EventBus.combatant_defeated.connect(_on_combatant_defeated)
	if EventBus.has_signal("dialogue_started"):
		EventBus.dialogue_started.connect(_on_dialogue_started)
	if EventBus.has_signal("dialogue_finished"):
		EventBus.dialogue_finished.connect(_on_dialogue_finished)

func _physics_process(delta: float) -> void:
	# Congelamento temporário para sincronização física deferred da transição temporal
	if _physics_freeze_frames > 0:
		_physics_freeze_frames -= 1
		velocity = Vector2.ZERO
		
		# No último frame de freeze, executa o teste de colisão
		if _physics_freeze_frames == 0 and _check_temporal_collision:
			_check_temporal_collision = false
			var test_res = test_move(global_transform, Vector2.ZERO, null, 0.08, true)
			if test_res:
				global_position = last_safe_position
				velocity = Vector2.ZERO
				EventBus.player_temporal_fallback.emit(last_safe_position)
				print("[PlayerController] Travamento detectado no frame físico. Reposicionado para fallback em: ", last_safe_position)
		return

	# Gravidade
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if combatant.is_defeated or _is_dying or _is_in_dialogue:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		move_and_slide()
		return

	# Pulo
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimento horizontal e direção
	var direction = Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
		if direction > 0:
			facing_right = true
			if hitboxes_pivot:
				hitboxes_pivot.scale.x = 1.0
		elif direction < 0:
			facing_right = false
			if hitboxes_pivot:
				hitboxes_pivot.scale.x = -1.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	move_and_slide()
	
	# Atualiza a última posição segura no chão se não estiver colidindo
	if is_on_floor() and not test_move(global_transform, Vector2.ZERO):
		last_safe_position = global_position

func _input(event: InputEvent) -> void:
	if combatant.is_defeated or _is_dying or _is_in_dialogue:
		return
	if event.is_action_pressed("attack_primary"):
		_perform_basic_attack()
	elif event.is_action_pressed("ability_primary"):
		_perform_fire_ability()

# Ponto de entrada de aplicação de dano lógico chamado pela Hurtbox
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
	tween.parallel().tween_property(poly, "color", Color(0.2, 0.4, 0.8, 1), 0.15)

func _on_combatant_defeated(combatant_id: String) -> void:
	if combatant_id == "kael":
		_trigger_defeat_sequence()

func _trigger_defeat_sequence() -> void:
	_is_dying = true
	var poly = get_node_or_null("Polygon2D")
	if poly:
		var tween = create_tween()
		tween.tween_property(poly, "rotation_degrees", 90.0, 0.25)
		tween.parallel().tween_property(poly, "color", Color(0.3, 0.3, 0.35, 1), 0.25)
	
	await get_tree().create_timer(1.5).timeout
	
	_is_dying = false
	if is_instance_valid(self) and not combatant.is_defeated:
		if poly:
			poly.rotation_degrees = 0.0
			poly.color = Color(0.2, 0.4, 0.8, 1)

# Aplica dano básico (físico/none) via ActionResolver usando a Hitbox física
func _perform_basic_attack() -> void:
	var current_time = Time.get_ticks_msec() / 1000.0
	print("[Player] Ataque básico disparado.")
	_spawn_melee_visual()
	
	var target_group = "dummies"
	if get_tree().get_nodes_in_group(target_group).size() == 0:
		target_group = "rivals"
		
	var result = ActionResolver.resolve_basic_attack(self, target_group, basic_attack_hitbox, current_time)
	
	if not result.success:
		debug_message_emitted.emit("Ataque Básico falhou: %s" % result.error_code)
	elif result.hit:
		# Feedback já foi processado no Combatant e emitido no EventBus
		pass
	else:
		if result.error_code == "out_of_range":
			debug_message_emitted.emit("Ataque Básico: Fora de alcance (dist: %.1fpx, limite: Hitbox)" % result.distance)
		elif result.error_code == "no_target":
			debug_message_emitted.emit("Ataque Básico: Nenhum alvo na cena!")

# Aplica dano de fogo via ActionResolver caso cooldown permita usando a Hitbox física
func _perform_fire_ability() -> void:
	var current_time = Time.get_ticks_msec() / 1000.0
	
	var target_group = "dummies"
	if get_tree().get_nodes_in_group(target_group).size() == 0:
		target_group = "rivals"
		
	var result = ActionResolver.resolve_ability(self, "coral_fire", progression, target_group, fire_ability_hitbox, current_time)
	
	if not result.success:
		if result.error_code == "on_cooldown":
			debug_message_emitted.emit("Coral/Fogo recusado: Ainda em Cooldown!")
			print("[Player] Habilidade Coral/Fogo recusada (Ainda em cooldown ou bloqueada).")
	else:
		print("[Player] Habilidade Coral/Fogo ativada com sucesso!")
		_spawn_fire_visual()
		if not result.hit:
			if result.error_code == "out_of_range":
				debug_message_emitted.emit("Coral/Fogo: Fora de alcance (dist: %.1fpx, limite: Hitbox)" % result.distance)
			elif result.error_code == "no_target":
				debug_message_emitted.emit("Coral/Fogo: Nenhum alvo na cena!")

func _spawn_melee_visual() -> void:
	var slash = Polygon2D.new()
	var dir = 1.0 if facing_right else -1.0
	
	# Pontos de uma meia-lua / crescente estilizada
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
	slash.color = Color(1.0, 1.0, 1.0, 0.9) # Começa branco brilhante
	add_child(slash)
	
	var tween = create_tween()
	# Efeito de dissolver e dissipar
	tween.tween_property(slash, "scale", Vector2(1.2, 1.2), 0.12)
	tween.parallel().tween_property(slash, "color", Color(0.3, 0.8, 1.0, 0.0), 0.12) # Termina em azul cyan transparente
	tween.tween_callback(slash.queue_free)

func _spawn_fire_visual() -> void:
	var dir = 1.0 if facing_right else -1.0
	
	# Beam Externo (Fogo Laranja/Vermelho)
	var fire_outer = Line2D.new()
	fire_outer.width = 16.0
	fire_outer.default_color = Color(0.95, 0.2, 0.1, 0.8) # Vermelho-laranja
	
	# Beam Interno (Núcleo Quente Amarelo/Branco)
	var fire_inner = Line2D.new()
	fire_inner.width = 6.0
	fire_inner.default_color = Color(1.0, 0.9, 0.3, 0.95) # Amarelo brilhante
	
	var points_outer = PackedVector2Array()
	var points_inner = PackedVector2Array()
	
	# Cria 6 segmentos com leve perturbação para efeito de chama/energia
	for i in range(6):
		var x = dir * (200.0 / 5.0) * i
		var y_offset = randf_range(-6.0, 6.0) if (i > 0 and i < 5) else 0.0
		points_outer.append(Vector2(x, y_offset))
		points_inner.append(Vector2(x, y_offset * 0.5))
		
	fire_outer.points = points_outer
	fire_inner.points = points_inner
	
	add_child(fire_outer)
	add_child(fire_inner)
	
	var tween = create_tween()
	tween.tween_property(fire_outer, "width", 0.0, 0.22)
	tween.parallel().tween_property(fire_inner, "width", 0.0, 0.22)
	tween.parallel().tween_property(fire_outer, "modulate:a", 0.0, 0.22)
	tween.parallel().tween_property(fire_inner, "modulate:a", 0.0, 0.22)
	
	tween.tween_callback(fire_outer.queue_free)
	tween.tween_callback(fire_inner.queue_free)

func _on_temporal_layer_changed(new_layer: String) -> void:
	# Habilita verificação e define freeze de frames físicos para sincronização
	_check_temporal_collision = true
	_physics_freeze_frames = 2

func _on_dialogue_started(_seq_id: String) -> void:
	_is_in_dialogue = true
	velocity = Vector2.ZERO

func _on_dialogue_finished(_seq_id: String) -> void:
	_is_in_dialogue = false

