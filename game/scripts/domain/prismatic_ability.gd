# prismatic_ability.gd
# Representação lógica de uma Habilidade Prismática (Entidade).
class_name PrismaticAbility
extends RefCounted

var id: String
var name: String
var element: String
var cooldown: float = 1.0 # em segundos
var last_used_time: float = -9999.0
var unlocked: bool = false

func _init(p_id: String, p_name: String, p_element: String, p_cooldown: float = 1.0) -> void:
	id = p_id
	name = p_name
	element = p_element
	cooldown = p_cooldown
	unlocked = false

# Verifica se a habilidade pode ser usada considerando estado de desbloqueio e cooldown
func can_use(current_time: float) -> bool:
	if not unlocked:
		return false
	return (current_time - last_used_time) >= cooldown

# Executa o uso da habilidade, atualizando a marca temporal se bem sucedido
func use(current_time: float) -> bool:
	if not can_use(current_time):
		return false
	last_used_time = current_time
	return true

# Gera um DamageEvent correspondente à habilidade
func generate_damage_event(source_id: String, target_id: String) -> DamageEvent:
	var damage_amount = 0.0
	var kb = Vector2.ZERO
	
	if id == "coral_fire":
		damage_amount = 15.0 # Dano de fogo Coral
		kb = Vector2(120.0, -40.0) # Knockback padrão
		
	return DamageEvent.new(source_id, target_id, damage_amount, element, kb, false)

