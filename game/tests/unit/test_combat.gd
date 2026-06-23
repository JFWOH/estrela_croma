# test_combat.gd
# Testes unitários para o sistema de combate base usando GUT.
extends GutTest

var _kael: Combatant = null
var _target: Combatant = null

func before_each() -> void:
	_kael = Combatant.new("kael", 100.0, 0.5)
	_target = Combatant.new("enemy", 50.0, 0.5)

func test_damage_reduces_hp() -> void:
	var event = DamageEvent.new("kael", "enemy", 20.0, "none")
	var success = _target.take_damage(event, 0.0)
	
	assert_true(success, "Dano válido deve retornar verdadeiro")
	assert_eq(_target.hp, 30.0, "HP do inimigo deve cair de 50 para 30")

func test_hp_never_goes_below_zero() -> void:
	var event = DamageEvent.new("kael", "enemy", 100.0)
	_target.take_damage(event, 0.0)
	
	assert_eq(_target.hp, 0.0, "HP deve parar em 0.0 e não ficar negativo")
	assert_true(_target.is_defeated, "Combatente deve estar marcado como derrotado")

func test_fatal_damage_defeats_combatant_and_emits_once() -> void:
	watch_signals(EventBus)
	
	# Aplica dano fatal
	var event1 = DamageEvent.new("kael", "enemy", 50.0)
	var success1 = _target.take_damage(event1, 0.0)
	
	assert_true(success1)
	assert_true(_target.is_defeated)
	assert_signal_emitted(EventBus, "combatant_defeated")
	assert_signal_emitted_with_parameters(EventBus, "combatant_defeated", ["enemy"])
	
	# Aplica novo dano após derrota
	var event2 = DamageEvent.new("kael", "enemy", 10.0)
	var success2 = _target.take_damage(event2, 1.0)
	
	assert_false(success2, "Combatente derrotado não deve receber mais dano")
	# Assert que foi emitido exatamente uma vez no total
	assert_signal_emit_count(EventBus, "combatant_defeated", 1, "Sinal de derrota deve ser emitido apenas uma única vez")


func test_iframe_ignores_subsequent_hits() -> void:
	var event1 = DamageEvent.new("kael", "enemy", 10.0)
	var event2 = DamageEvent.new("kael", "enemy", 15.0)
	
	# Hit 1 (tempo = 0.0s) - passa
	var hit1 = _target.take_damage(event1, 0.0)
	assert_true(hit1, "Primeiro hit deve ser aplicado")
	assert_eq(_target.hp, 40.0)
	
	# Hit 2 (tempo = 0.3s - dentro de 0.5s iframe) - ignorado
	var hit2 = _target.take_damage(event2, 0.3)
	assert_false(hit2, "Hit dentro de iframe deve ser ignorado")
	assert_eq(_target.hp, 40.0, "HP não deve mudar")
	
	# Hit 3 (tempo = 0.6s - fora do iframe) - passa
	var hit3 = _target.take_damage(event2, 0.6)
	assert_true(hit3, "Hit fora do iframe deve ser aplicado")
	assert_eq(_target.hp, 25.0)

func test_invalid_amount_ignored() -> void:
	var event = DamageEvent.new("kael", "enemy", -10.0) # Dano negativo
	var success = _target.take_damage(event, 0.0)
	
	assert_false(success, "Dano negativo deve ser ignorado")
	assert_eq(_target.hp, 50.0, "HP não deve ser alterado ou curado")

func test_coral_fire_generates_and_applies_fire_damage() -> void:
	var ability = PrismaticAbility.new("coral_fire", "Coral Fire", "fire", 1.5)
	ability.unlocked = true
	
	# Gera o dano
	var event = ability.generate_damage_event("kael", "enemy")
	assert_not_null(event, "Deve gerar um DamageEvent válido")
	assert_eq(event.element, "fire", "Elemento do evento deve ser 'fire'")
	assert_eq(event.amount, 15.0, "Dano base de Coral Fire deve ser 15")
	
	# Aplica o dano
	watch_signals(EventBus)
	var success = _target.take_damage(event, 0.0)
	
	assert_true(success, "Dano da habilidade deve ser aplicado com sucesso")
	assert_eq(_target.hp, 35.0, "HP do inimigo deve cair de 50 para 35")
	assert_signal_emitted(EventBus, "damage_applied")
	assert_signal_emitted_with_parameters(EventBus, "damage_applied", ["kael", "enemy", 15.0, "fire", Vector2(120.0, -40.0), false])
