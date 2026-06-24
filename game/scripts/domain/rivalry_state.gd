# rivalry_state.gd
# Representação lógica e evolução do estado de rivalidade com Lysia (rivalry_contract).
class_name RivalryState
extends RefCounted

const STATE_HOSTILE = "hostile"
const STATE_COMPETITIVE = "competitive"
const STATE_RELUCTANT_ALLY = "reluctant_ally"
const STATE_TRUSTED_ALLY = "trusted_ally"

var current_state: String = STATE_HOSTILE
var rewards_granted: Dictionary = {}

func _init(initial_state: String = STATE_HOSTILE) -> void:
	current_state = initial_state
	rewards_granted = {}

# Transição de estado de forma controlada
func transition_to(new_state: String) -> bool:
	var valid_states = [STATE_HOSTILE, STATE_COMPETITIVE, STATE_RELUCTANT_ALLY, STATE_TRUSTED_ALLY]
	if not new_state in valid_states:
		return false
		
	if current_state == new_state:
		return false
		
	var old_state = current_state
	current_state = new_state
	EventBus.rivalry_state_changed.emit(old_state, new_state)
	print("[RivalryState] Estado de rivalidade alterado de '%s' para '%s'" % [old_state, new_state])
	return true

# Concede uma recompensa de forma idempotente
func grant_reward(reward_id: String) -> bool:
	if rewards_granted.has(reward_id) and rewards_granted[reward_id] == true:
		return false # Já concedida anteriormente nesta sessão
		
	rewards_granted[reward_id] = true
	return true
