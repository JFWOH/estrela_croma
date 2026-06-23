# damage_event.gd
# Representação estruturada de um evento de aplicação de dano (Entidade/Estrutura).
class_name DamageEvent
extends RefCounted

var source_id: String
var target_id: String
var amount: float
var element: String
var knockback: Vector2
var critical: bool

func _init(
	p_source_id: String,
	p_target_id: String,
	p_amount: float,
	p_element: String = "none",
	p_knockback: Vector2 = Vector2.ZERO,
	p_critical: bool = false
) -> void:
	source_id = p_source_id
	target_id = p_target_id
	amount = p_amount
	element = p_element
	knockback = p_knockback
	critical = p_critical
