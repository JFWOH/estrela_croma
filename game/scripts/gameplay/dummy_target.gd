# dummy_target.gd
# Alvo de treino (Dummy) para testes de combate.
extends CharacterBody2D

var combatant: Combatant
@onready var polygon: Polygon2D = $Polygon2D

func _ready() -> void:
	# Inicializa combatente com 50 HP e 0.5s de iframe
	combatant = Combatant.new(name.to_lower(), 50.0, 0.5)

# Ponto de entrada de aplicação de dano lógico chamado pelo Player
func apply_damage(event: DamageEvent, current_time: float) -> void:
	if combatant.take_damage(event, current_time):
		_flash_effect()
		
		if combatant.is_defeated:
			_set_defeated_visuals()

func _flash_effect() -> void:
	if not polygon:
		return
	polygon.color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(self) and not combatant.is_defeated:
		polygon.color = Color.RED

func _set_defeated_visuals() -> void:
	if polygon:
		polygon.color = Color.DARK_GRAY
