# lysia_rival_controller.gd
# Lógica da IA determinística simples e física da rival Lysia (rivalry_contract).
extends CharacterBody2D
class_name LysiaRivalController

const SPEED = 120.0
const ATTACK_COOLDOWN = 1.5

var combatant: Combatant
var is_ia_enabled: bool = false
var last_attack_time: float = -9999.0

@onready var hitboxes_pivot: Node2D = $HitboxesPivot
@onready var basic_attack_hitbox: Area2D = $HitboxesPivot/BasicAttackHitbox
@onready var hurtbox: Area2D = $Hurtbox

var _player: CharacterBody2D = null

func _ready() -> void:
	combatant = Combatant.new("lysia", 80.0, 0.4)
	is_ia_enabled = false
	
	# Adiciona ao grupo correspondente para que possa ser filtrada em queries de combate
	add_to_group("rivals")
	
	call_deferred("_find_player")

func _find_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		_player = players[0]

func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	
	if is_ia_enabled and is_instance_valid(_player) and not combatant.is_defeated:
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
		
	# 1. Movimentação se longe
	if distance_x > 120.0:
		velocity.x = dir * SPEED
	# 2. Ataque se perto e fora de cooldown
	elif distance_x < 80.0:
		velocity.x = 0.0
		var current_time = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= ATTACK_COOLDOWN:
			_perform_attack(current_time)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

func _perform_attack(current_time: float) -> void:
	last_attack_time = current_time
	print("[Lysia] Atacando o player.")
	_spawn_slash_visual()
	
	var result = ActionResolver.resolve_basic_attack(self, "player", basic_attack_hitbox, current_time)
	if result.success and result.hit:
		print("[Lysia] Acertou o player!")

func enable_ia(enabled: bool) -> void:
	is_ia_enabled = enabled
	if not enabled:
		velocity.x = 0.0

func _spawn_slash_visual() -> void:
	var slash = Line2D.new()
	slash.width = 5.0
	slash.default_color = Color(0.6, 0.1, 0.8, 0.8) # Roxo / Violeta
	
	var dir = hitboxes_pivot.scale.x
	slash.points = PackedVector2Array([
		Vector2(0, -15),
		Vector2(dir * 35, -5),
		Vector2(dir * 45, 15),
		Vector2(dir * 35, 25),
		Vector2(0, 15)
	])
	add_child(slash)
	
	var tween = create_tween()
	tween.tween_property(slash, "modulate:a", 0.0, 0.15)
	tween.tween_callback(slash.queue_free)
