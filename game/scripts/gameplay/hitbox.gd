# hitbox.gd
# Componente físico de colisão para disparar ataques e habilidades.
class_name Hitbox
extends Area2D

func _ready() -> void:
	monitoring = true
	monitorable = false
	# Não ocupa nenhuma camada (outras coisas não colidem com a hitbox),
	# mas monitora a camada 3 (Hurtboxes), que tem o valor de bitmask 4.
	collision_layer = 0
	collision_mask = 4
