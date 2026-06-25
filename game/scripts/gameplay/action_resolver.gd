# action_resolver.gd
# Adapter de gameplay para orquestrar e validar ações antes da aplicação no domínio.
class_name ActionResolver
extends RefCounted

# Resultado estruturado de resolução de uma ação
class ActionResolutionResult extends RefCounted:
	var success: bool = false
	var hit: bool = false
	var target_id: String = ""
	var distance: float = 999999.0
	var error_code: String = "none" # "out_of_range", "on_cooldown", "no_target", "none"
	var damage_applied: float = 0.0
	var ability_id: String = ""

# Resolve um ataque básico físico usando a área física (Hitbox) passada
static func resolve_basic_attack(attacker: Node2D, target_group: String, attack_hitbox: Area2D, current_time: float) -> ActionResolutionResult:
	var result = ActionResolutionResult.new()
	var targets = attacker.get_tree().get_nodes_in_group(target_group)
	
	print("[ActionResolver] Contagem de alvos no grupo '", target_group, "': ", targets.size())
	if targets.size() == 0:
		result.error_code = "no_target"
		return result
		
	# Verifica as áreas sobrepostas na física
	var overlapping_areas = attack_hitbox.get_overlapping_areas()
	print("[ActionResolver] Overlapping areas brutas: ", overlapping_areas)

	# Filtra apenas por Hurtboxes válidas (ignorando a do próprio atacante)
	var hurtboxes: Array = []
	for area in overlapping_areas:
		if area is Hurtbox:
			var owner_node = area.get_combatant_owner()
			print("[ActionResolver] Hurtbox detectada: ", area.name, " (Dono: ", owner_node.name if owner_node else "null", ")")
			if owner_node != attacker:
				hurtboxes.append(area)
			else:
				print("[ActionResolver] Filtro auto-acerto barrou a hurtbox do próprio atacante.")
			
	if hurtboxes.size() == 0:
		result.error_code = "out_of_range"
		# Para dar feedback de distância aproximada ao Dummy mais próximo (mesmo fora de alcance)
		var min_dist = 999999.0
		for target in targets:
			var dist = attacker.global_position.distance_to(target.global_position)
			if dist < min_dist:
				min_dist = dist
		result.distance = min_dist
		return result
		
	result.success = true # Comando executado
	
	# Encontra a Hurtbox mais próxima
	var closest_hurtbox: Hurtbox = null
	var min_dist = 999999.0
	
	for hurtbox in hurtboxes:
		var dist = attacker.global_position.distance_to(hurtbox.global_position)
		if dist < min_dist:
			min_dist = dist
			closest_hurtbox = hurtbox
			
	result.distance = min_dist
	
	if closest_hurtbox:
		var target = closest_hurtbox.get_combatant_owner()
		if target:
			result.target_id = target.name.to_lower()
			var damage_amount = 10.0
			var damage_event = DamageEvent.new(attacker.name.to_lower(), result.target_id, damage_amount, "none")
			
			closest_hurtbox.take_hit(damage_event, current_time)
			result.hit = true
			result.damage_applied = damage_amount
			result.error_code = "none"
			
	return result

# Resolve o uso de uma habilidade elementar via progression manager e hitbox física
static func resolve_ability(attacker: Node2D, ability_id: String, progression: ProgressionManager, target_group: String, attack_hitbox: Area2D, current_time: float) -> ActionResolutionResult:
	var result = ActionResolutionResult.new()
	result.ability_id = ability_id
	
	# Cooldown de domínio verificado pelo ProgressionManager
	if not progression.use_ability(ability_id, current_time):
		result.error_code = "on_cooldown"
		return result
		
	result.success = true
	var ability = progression.abilities[ability_id]
	var targets = attacker.get_tree().get_nodes_in_group(target_group)
	
	if targets.size() == 0:
		result.error_code = "no_target"
		return result
		
	var overlapping_areas = attack_hitbox.get_overlapping_areas()

	# Filtra por Hurtboxes válidas (ignorando a do próprio atacante)
	var hurtboxes: Array = []
	for area in overlapping_areas:
		if area is Hurtbox:
			if area.get_combatant_owner() != attacker:
				hurtboxes.append(area)
			
	if hurtboxes.size() == 0:
		result.error_code = "out_of_range"
		# Para dar feedback de distância aproximada ao Dummy mais próximo (mesmo fora de alcance)
		var min_dist = 999999.0
		for target in targets:
			var dist = attacker.global_position.distance_to(target.global_position)
			if dist < min_dist:
				min_dist = dist
		result.distance = min_dist
		return result
		
	# Encontra a Hurtbox mais próxima
	var closest_hurtbox: Hurtbox = null
	var min_dist = 999999.0
	
	for hurtbox in hurtboxes:
		var dist = attacker.global_position.distance_to(hurtbox.global_position)
		if dist < min_dist:
			min_dist = dist
			closest_hurtbox = hurtbox
			
	result.distance = min_dist
	
	if closest_hurtbox:
		var target = closest_hurtbox.get_combatant_owner()
		if target:
			result.target_id = target.name.to_lower()
			var damage_event = ability.generate_damage_event(attacker.name.to_lower(), result.target_id)
			
			closest_hurtbox.take_hit(damage_event, current_time)
			result.hit = true
			result.damage_applied = damage_event.amount
			result.error_code = "none"
			
	return result
