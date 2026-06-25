# EventBus.gd
# Canal de comunicação centralizado para eventos desacoplados (Event Bus Pattern).
extends Node

# --- Sinais de Fragmentos e Habilidades (fragment_contract & ability_contract) ---
signal fragment_collected(fragment_id: String)
signal ability_unlocked(ability_id: String)

# --- Sinais de Rivalidade (rivalry_contract) ---
signal duel_started(duel_id: String)
signal duel_finished(winner: String, reward_id: String)
signal rivalry_state_changed(old_state: String, new_state: String)
signal combo_attack_available(combo_id: String)

# --- Sinais de Combate (combat_contract) ---
signal damage_applied(source_id: String, target_id: String, amount: float, element: String, knockback: Vector2, critical: bool)
signal combatant_defeated(combatant_id: String)

# --- Sinais de Diálogo (dialogue_contract) ---
signal dialogue_started(sequence_id: String)
signal dialogue_finished(sequence_id: String)

# --- Sinais de Cena e Navegação (scene_contract) ---
signal scene_transition_requested(from_scene: String, to_scene: String, payload: Dictionary)
signal scene_transition_completed(to_scene: String)

# --- Sinais de Anomalia Temporal (time_anomaly_contract) ---
signal temporal_layer_changed(new_layer: String)
signal player_temporal_fallback(fallback_position: Vector2)
signal temporal_incident_triggered()

