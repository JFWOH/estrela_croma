# hurtbox.gd
# Componente físico de colisão para receber ataques e habilidades.
class_name Hurtbox
extends Area2D

# Referência explícita ao combatente dono desta Hurtbox.
@export var combatant_owner: Node2D

func _ready() -> void:
	monitoring = false
	monitorable = true
	# Pertence à camada 3 (Hurtboxes), valor de bitmask 4. Não monitora nenhuma camada.
	collision_layer = 4
	collision_mask = 0

# Retorna o combatente associado a esta hurtbox resolvido com segurança
func get_combatant_owner() -> Node2D:
	var receiver = combatant_owner
	if not is_instance_valid(receiver):
		if is_instance_valid(get_parent()) and get_parent().has_method("apply_damage"):
			receiver = get_parent()
		elif is_instance_valid(owner) and owner.has_method("apply_damage"):
			receiver = owner
	return receiver

# Recebe e valida a aplicação do dano antes de repassar ao combatente associado
func take_hit(event: DamageEvent, current_time: float) -> void:
	var receiver = get_combatant_owner()
	if is_instance_valid(receiver):
		receiver.apply_damage(event, current_time)
	else:
		push_error("Hurtbox '%s': Nenhum receptor de dano válido com o método 'apply_damage' encontrado!" % name)
