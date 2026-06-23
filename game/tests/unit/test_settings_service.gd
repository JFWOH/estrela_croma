# test_settings_service.gd
# Testes unitários para o SettingsService usando GUT.
extends GutTest

const TEST_SETTINGS_PATH = "user://settings.cfg"

func before_each() -> void:
	# Garante que começamos com um arquivo limpo de configurações de teste
	_delete_test_settings_file()
	SettingsService.load_settings()

func after_all() -> void:
	# Limpa o arquivo de configurações de teste após todos os testes rodarem
	_delete_test_settings_file()

func _delete_test_settings_file() -> void:
	if FileAccess.file_exists(TEST_SETTINGS_PATH):
		DirAccess.remove_absolute(TEST_SETTINGS_PATH)

func test_settings_service_autoload_exists() -> void:
	assert_not_null(SettingsService, "SettingsService autoload deve estar registrado e acessível")

func test_default_settings() -> void:
	assert_eq(SettingsService.get_volume("master"), 0.8, "Volume Master padrão deve ser 0.8")
	assert_eq(SettingsService.get_volume("music"), 0.8, "Volume Music padrão deve ser 0.8")
	assert_eq(SettingsService.get_accessibility_setting("text_size"), "medium", "Tamanho do texto padrão deve ser 'medium'")
	assert_eq(SettingsService.get_input_key("jump"), KEY_SPACE, "Tecla Jump padrão deve ser KEY_SPACE (Space)")

func test_set_and_save_settings() -> void:
	# Modifica e persiste valores
	SettingsService.set_volume("master", 0.3)
	SettingsService.set_accessibility_setting("text_size", "large")
	SettingsService.set_input_key("jump", KEY_ENTER)
	
	# Verifica que os valores mudaram na memória imediata
	assert_eq(SettingsService.get_volume("master"), 0.3)
	assert_eq(SettingsService.get_accessibility_setting("text_size"), "large")
	assert_eq(SettingsService.get_input_key("jump"), KEY_ENTER)
	
	# Recarrega do disco para validar a persistência real
	SettingsService.load_settings()
	assert_eq(SettingsService.get_volume("master"), 0.3, "Volume Master deve ser persistido como 0.3")
	assert_eq(SettingsService.get_accessibility_setting("text_size"), "large", "Tamanho de texto deve ser persistido como 'large'")
	assert_eq(SettingsService.get_input_key("jump"), KEY_ENTER, "Tecla Jump deve ser persistida como KEY_ENTER (Enter)")
