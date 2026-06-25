# SettingsService.gd
# Serviço global para carregar, alterar, persistir e gerenciar as configurações do jogo.
extends Node

const SETTINGS_FILE_PATH = "user://settings.cfg"
const CURRENT_SCHEMA_VERSION = 1

# Configurações padrão
var _settings = {
	"meta": {
		"schema_version": CURRENT_SCHEMA_VERSION
	},
	"audio": {
		"master_volume": 0.8,
		"music_volume": 0.8,
		"sfx_volume": 0.8,
		"dialogue_volume": 0.8
	},
	"accessibility": {
		"text_size": "medium", # small, medium, large
		"color_blind_mode": "none", # none, protanopia, deuteranopia, tritanopia
		"visual_cues_enabled": true, # alternativa visual para feedbacks sonoros/cores
		"dialogue_auto_advance": false
	},
	"input": {
		# Mapeamentos de teclas padrão
		"move_left": KEY_A,
		"move_right": KEY_D,
		"move_up": KEY_W,
		"move_down": KEY_S,
		"jump": KEY_SPACE,
		"attack_primary": KEY_J,
		"ability_primary": KEY_K,
		"interact": KEY_E,
		"pause": KEY_ESCAPE,
		"temporal_shift": KEY_L
	}
}

func _ready() -> void:
	load_settings()
	# Inicializa as ações no InputMap do Godot a partir das teclas carregadas
	for action in _settings.input.keys():
		_update_godot_input_map(action, _settings.input[action])

# Salva as configurações atuais no formato ConfigFile
func save_settings() -> void:
	var config = ConfigFile.new()
	
	# Salva metadados
	config.set_value("meta", "schema_version", _settings.meta.schema_version)
	
	# Salva seções
	for section in ["audio", "accessibility", "input"]:
		for key in _settings[section].keys():
			config.set_value(section, key, _settings[section][key])
			
	var err = config.save(SETTINGS_FILE_PATH)
	if err != OK:
		push_error("SettingsService: Erro ao salvar configurações: %d" % err)

# Carrega as configurações do arquivo ConfigFile, com fallback seguro para defaults
func load_settings() -> void:
	var config = ConfigFile.new()
	var err = config.load(SETTINGS_FILE_PATH)
	
	if err == ERR_FILE_NOT_FOUND:
		# Primeira execução, salvar configurações iniciais padrão
		save_settings()
		return
	elif err != OK:
		push_error("SettingsService: Erro ao carregar configurações: %d. Usando defaults." % err)
		return
		
	# Validação de schema_version
	var loaded_version = config.get_value("meta", "schema_version", 0)
	if loaded_version != CURRENT_SCHEMA_VERSION:
		# Se a versão for diferente, realiza migração ou sobrescreve se inválido
		push_warning("SettingsService: Versão do schema diferente (esperado: %d, obtido: %d). Aplicando migração básica." % [CURRENT_SCHEMA_VERSION, loaded_version])
		# Nota: Como é v1, apenas sobrescrevemos/salvamos o novo padrão por enquanto
		save_settings()
		return

	# Lê as seções com fallbacks seguros
	for section in ["audio", "accessibility", "input"]:
		for key in _settings[section].keys():
			_settings[section][key] = config.get_value(section, key, _settings[section][key])

# --- Getters e Setters Auxiliares ---

func get_volume(bus_name: String) -> float:
	var key = bus_name.to_lower() + "_volume"
	return _settings.audio.get(key, 0.8)

func set_volume(bus_name: String, value: float) -> void:
	var key = bus_name.to_lower() + "_volume"
	if _settings.audio.has(key):
		_settings.audio[key] = clampf(value, 0.0, 1.0)
		save_settings()

func get_accessibility_setting(key: String) -> Variant:
	return _settings.accessibility.get(key, null)

func set_accessibility_setting(key: String, value: Variant) -> void:
	if _settings.accessibility.has(key):
		_settings.accessibility[key] = value
		save_settings()

func get_input_key(action_name: String) -> int:
	return _settings.input.get(action_name, KEY_NONE)

func set_input_key(action_name: String, key_code: int) -> void:
	if _settings.input.has(action_name):
		_settings.input[action_name] = key_code
		save_settings()
		# Atualiza dinamicamente o InputMap do Godot se o motor estiver ativo
		_update_godot_input_map(action_name, key_code)

# Aplica a tecla remapeada no InputMap global da engine, incluindo teclas secundárias padrão
func _update_godot_input_map(action_name: String, key_code: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	
	# Limpa inputs antigos do teclado para esta ação
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			InputMap.action_erase_event(action_name, event)
			
	# 1. Adiciona a tecla principal (remapeada)
	_add_key_to_action(action_name, key_code)
	
	# 2. Adiciona teclas secundárias padrão do MVP (setas, Z, X) para facilidade de jogo
	match action_name:
		"move_left":
			_add_key_to_action(action_name, KEY_LEFT)
		"move_right":
			_add_key_to_action(action_name, KEY_RIGHT)
		"move_up":
			_add_key_to_action(action_name, KEY_UP)
		"move_down":
			_add_key_to_action(action_name, KEY_DOWN)
		"attack_primary":
			_add_key_to_action(action_name, KEY_Z)
		"ability_primary":
			_add_key_to_action(action_name, KEY_X)
		"pause":
			_add_key_to_action(action_name, KEY_P)

func _add_key_to_action(action_name: String, key_code: int) -> void:
	var event = InputEventKey.new()
	event.keycode = key_code as Key
	event.physical_keycode = key_code as Key
	InputMap.action_add_event(action_name, event)

