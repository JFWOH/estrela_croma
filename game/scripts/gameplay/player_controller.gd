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
	
	# Criar Hurtbox dinamicamente para Kael
	var hurtbox_node = Hurtbox.new()
	hurtbox_node.name = "Hurtbox"
	hurtbox_node.combatant_owner = self
	var shape_node = CollisionShape2D.new()
	var rect_shape = RectangleShape2D.new()
	rect_shape.size = Vector2(48, 64)
	shape_node.shape = rect_shape
	hurtbox_node.add_child(shape_node)
	add_child(hurtbox_node)
	
	last_safe_position = global_position
	EventBus.temporal_layer_changed.connect(_on_temporal_layer_changed)

func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y += GRAVITY * delta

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
	if event.is_action_pressed("attack_primary"):
		_perform_basic_attack()
	elif event.is_action_pressed("ability_primary"):
		_perform_fire_ability()

# Ponto de entrada de aplicação de dano lógico chamado pela Hurtbox
func apply_damage(event: DamageEvent, current_time: float) -> void:
	if combatant.take_damage(event, current_time):
		_flash_effect()

func _flash_effect() -> void:
	var polygon = get_node_or_null("Polygon2D")
	if not polygon:
		return
	polygon.color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(self) and not combatant.is_defeated:
		polygon.color = Color(0.2, 0.4, 0.8, 1) # Retorna ao azul do Kael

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
	var slash = Line2D.new()
	slash.width = 6.0
	slash.default_color = Color(0.9, 0.9, 0.9, 0.8) # Cinza claro / Branco
	
	var dir = 1.0 if facing_right else -1.0
	
	# Desenha um arco de corte na frente do jogador correspondente à área da hitbox
	slash.points = PackedVector2Array([
		Vector2(0, -20),
		Vector2(dir * 40, -10),
		Vector2(dir * 50, 10),
		Vector2(dir * 40, 30),
		Vector2(0, 20)
	])
	add_child(slash)
	
	var tween = create_tween()
	tween.tween_property(slash, "modulate:a", 0.0, 0.12)
	tween.tween_callback(slash.queue_free)

func _spawn_fire_visual() -> void:
	var fire = Line2D.new()
	fire.width = 10.0
	fire.default_color = Color(1.0, 0.35, 0.0, 0.95) # Laranja fogo vibrante
	
	var dir = 1.0 if facing_right else -1.0
	
	# Linha representando o raio de fogo correspondente ao alcance da FireAbilityHitbox (200px)
	fire.points = PackedVector2Array([
		Vector2(0, 0),
		Vector2(dir * 200, 0)
	])
	add_child(fire)
	
	var tween = create_tween()
	tween.tween_property(fire, "width", 0.0, 0.2)
	tween.parallel().tween_property(fire, "modulate:a", 0.0, 0.2)
	tween.tween_callback(fire.queue_free)

func _on_temporal_layer_changed(new_layer: String) -> void:
	# Aguarda a atualização física síncrona (próximo frame físico)
	await get_tree().physics_frame
	
	# Se o player estiver sobreposto com um colisor, realiza o fallback
	if test_move(global_transform, Vector2.ZERO):
		global_position = last_safe_position
		velocity = Vector2.ZERO
		EventBus.player_temporal_fallback.emit(last_safe_position)
		print("[PlayerController] Travamento detectado. Reposicionado para fallback em: ", last_safe_position)
