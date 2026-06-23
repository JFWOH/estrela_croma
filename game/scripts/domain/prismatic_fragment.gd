# prismatic_fragment.gd
# Representação lógica de um Fragmento Prismático (Entidade).
class_name PrismaticFragment
extends RefCounted

var id: String
var element: String
var ability_id: String
var collected: bool = false

func _init(p_id: String, p_element: String, p_ability_id: String) -> void:
	id = p_id
	element = p_element
	ability_id = p_ability_id
	collected = false

func collect() -> bool:
	if collected:
		return false
	collected = true
	return true
