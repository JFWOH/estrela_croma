# combatant.gd
# Representação lógica de uma entidade combatente no domínio.
class_name Combatant
extends RefCounted

var id: String
var max_hp: float
var hp: float
var is_defeated: bool = false
var iframe_duration: float = 0.5
var last_hit_time: float = -9999.0

func _init(p_id: String, p_max_hp: float, p_iframe_duration: float = 0.5) -> void:
	id = p_id
	max_hp = p_max_hp
	hp = p_max_hp
	iframe_duration = p_iframe_duration
	is_defeated = false
	last_hit_time = -9999.0

# Verifica se o combatente está invulnerável com base na marca de tempo atual
func is_invulnerable(current_time: float) -> bool:
	if last_hit_time == -9999.0:
		return false
	return (current_time - last_hit_time) < iframe_duration

# Aplica dano determinístico a partir de um DamageEvent
func take_damage(event: DamageEvent, current_time: float) -> bool:
	if is_defeated:
		return false
		
	# Dano menor ou igual a zero é ignorado (não deve curar)
	if event.amount <= 0.0:
		return false
		
	# Validação de iframes (primeiro hit passa sempre por causa do -9999.0)
	if is_invulnerable(current_time):
		return false
		
	# Aplicação do dano
	hp = maxf(0.0, hp - event.amount)
	last_hit_time = current_time
	
	# Emite sinal geral de dano aplicado no EventBus
	EventBus.damage_applied.emit(
		event.source_id,
		event.target_id,
		event.amount,
		event.element,
		event.knockback,
		event.critical
	)
	
	# Verifica se foi derrotado
	if hp == 0.0 and not is_defeated:
		is_defeated = true
		# Emite o sinal de derrota no EventBus se o sinal existir
		if EventBus.has_signal("combatant_defeated"):
			EventBus.combatant_defeated.emit(id)
			
	return true

# Restaura a vida do combatente ao máximo e limpa o estado de derrota
func reset_to_full_health() -> void:
	hp = max_hp
	is_defeated = false
	last_hit_time = -9999.0

