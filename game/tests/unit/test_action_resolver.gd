# test_action_resolver.gd
# Testes unitários para o gameplay adapter ActionResolver usando colisões físicas.
extends GutTest

var attacker: CharacterBody2D
var target: CharacterBody2D
var progression: ProgressionManager

func before_each() -> void:
	var player_scene = load("res://scenes/characters/player.tscn")
	attacker = player_scene.instantiate()
	attacker.name = "Player"
	attacker.global_position = Vector2(0, 0)
	get_tree().root.add_child(attacker)
	
	progression = ProgressionManager.new()
	attacker.progression = progression
	# Desbloqueia Coral/Fogo para o teste
	if progression.abilities.has("coral_fire"):
		progression.abilities["coral_fire"].unlocked = true

func after_each() -> void:
	if is_instance_valid(attacker):
		attacker.free()
	if is_instance_valid(target):
		target.free()

func _setup_target(pos: Vector2) -> void:
	var dummy_scene = load("res://scenes/characters/dummy_target.tscn")
	target = dummy_scene.instantiate()
	target.name = "DummyTarget"
	target.global_position = pos
	get_tree().root.add_child(target)

func test_basic_attack_no_target() -> void:
	# Sem dummy na árvore
	var hitbox = attacker.basic_attack_hitbox
	var result = ActionResolver.resolve_basic_attack(attacker, "dummies", hitbox, 0.0)
	assert_false(result.hit)
	assert_eq(result.error_code, "no_target")

func test_basic_attack_out_of_range() -> void:
	_setup_target(Vector2(200, 0)) # Longe do alcance da hitbox (que é de 80px)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var hitbox = attacker.basic_attack_hitbox
	var result = ActionResolver.resolve_basic_attack(attacker, "dummies", hitbox, 0.0)
	assert_false(result.success)
	assert_false(result.hit)
	assert_eq(result.error_code, "out_of_range")
	assert_almost_eq(result.distance, 200.0, 0.1)

func test_basic_attack_in_range() -> void:
	_setup_target(Vector2(40, 0)) # Dentro da hitbox (tamanho de 80px, centro posicionado em +40, então 40px está no meio)
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var hitbox = attacker.basic_attack_hitbox
	var result = ActionResolver.resolve_basic_attack(attacker, "dummies", hitbox, 0.0)
	assert_true(result.success)
	assert_true(result.hit)
	assert_eq(result.error_code, "none")
	assert_eq(result.damage_applied, 10.0)
	assert_eq(target.combatant.hp, 40.0) # HP inicial 50 - 10

func test_ability_on_cooldown() -> void:
	_setup_target(Vector2(40, 0))
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var hitbox = attacker.fire_ability_hitbox
	# Primeiro uso
	var r1 = ActionResolver.resolve_ability(attacker, "coral_fire", progression, "dummies", hitbox, 10.0)
	assert_true(r1.success)
	assert_true(r1.hit)
	
	# Segundo uso imediato (em cooldown)
	var r2 = ActionResolver.resolve_ability(attacker, "coral_fire", progression, "dummies", hitbox, 10.1)
	assert_false(r2.success)
	assert_eq(r2.error_code, "on_cooldown")
