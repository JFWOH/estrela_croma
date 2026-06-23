# progression_manager.gd
# Gerenciador de domínio para inventário de fragmentos e habilidades prismáticas.
class_name ProgressionManager
extends RefCounted

# Inventário de fragmentos (id: String -> PrismaticFragment)
var fragments: Dictionary = {}

# Registro de habilidades (id: String -> PrismaticAbility)
var abilities: Dictionary = {}

func _init() -> void:
	_initialize_database()

# Inicialização com os dados do MVP de acordo com o contrato
func _initialize_database() -> void:
	var fragment_configs = {
		"coral": ["fire", "coral_fire"],
		"ambar": ["earth", "ambar_defense"],
		"jade": ["life", "jade_heal"],
		"safira": ["water", "safira_control"],
		"ametista": ["air", "ametista_dash"],
		"onix": ["shadow", "onix_evasion"],
		"citrino": ["ether", "citrino_time"]
	}
	
	for key in fragment_configs.keys():
		var element = fragment_configs[key][0]
		var ability_id = fragment_configs[key][1]
		fragments[key] = PrismaticFragment.new(key, element, ability_id)
		
	# Habilidade Coral/Fogo com implementação real, e demais stubs
	abilities["coral_fire"] = PrismaticAbility.new("coral_fire", "Coral Fire", "fire", 1.5)
	abilities["ambar_defense"] = PrismaticAbility.new("ambar_defense", "Amber Shield", "earth", 5.0)
	abilities["jade_heal"] = PrismaticAbility.new("jade_heal", "Jade Heal", "life", 8.0)
	abilities["safira_control"] = PrismaticAbility.new("safira_control", "Sapphire Flow", "water", 3.0)
	abilities["ametista_dash"] = PrismaticAbility.new("ametista_dash", "Amethyst Dash", "air", 2.0)
	abilities["onix_evasion"] = PrismaticAbility.new("onix_evasion", "Onyx Evasion", "shadow", 4.0)
	abilities["citrino_time"] = PrismaticAbility.new("citrino_time", "Citrino Time Shift", "ether", 10.0)

# Coleta um fragmento e desbloqueia sua respectiva habilidade de forma idempotente
func collect_fragment(fragment_id: String) -> bool:
	if not fragments.has(fragment_id):
		push_error("ProgressionManager: Tentativa de coletar fragmento inválido: %s" % fragment_id)
		return false
		
	var fragment: PrismaticFragment = fragments[fragment_id]
	
	# Chamada ao método interno de coleta. Retorna falso se já coletado.
	if not fragment.collect():
		return false
		
	# Emissão do evento de coleta no EventBus
	EventBus.fragment_collected.emit(fragment_id)
	
	# Desbloqueio da habilidade associada
	var ability_id = fragment.ability_id
	if abilities.has(ability_id):
		var ability: PrismaticAbility = abilities[ability_id]
		if not ability.unlocked:
			ability.unlocked = true
			EventBus.ability_unlocked.emit(ability_id)
			
	return true

# Consulta o estado de coleta do fragmento
func is_fragment_collected(fragment_id: String) -> bool:
	if fragments.has(fragment_id):
		return fragments[fragment_id].collected
	return false

# Consulta o estado de desbloqueio de uma habilidade
func is_ability_unlocked(ability_id: String) -> bool:
	if abilities.has(ability_id):
		return abilities[ability_id].unlocked
	return false

# Tenta utilizar uma habilidade baseando-se no cooldown e tempo atual fornecido
func use_ability(ability_id: String, current_time: float) -> bool:
	if abilities.has(ability_id):
		return abilities[ability_id].use(current_time)
	return false
