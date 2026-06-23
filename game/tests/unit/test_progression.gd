# test_progression.gd
# Testes unitários para o gerenciamento de progressão, fragmentos e habilidades.
extends GutTest

var _manager: ProgressionManager = null

func before_each() -> void:
	_manager = ProgressionManager.new()

func test_coral_fragment_collection_marks_collected() -> void:
	assert_false(_manager.is_fragment_collected("coral"), "O Fragmento Coral não deve estar coletado inicialmente")
	var success = _manager.collect_fragment("coral")
	assert_true(success, "Coleta do Fragmento Coral pela primeira vez deve ser bem-sucedida")
	assert_true(_manager.is_fragment_collected("coral"), "O Fragmento Coral deve ser marcado como coletado")

func test_coral_fragment_collection_emits_event() -> void:
	watch_signals(EventBus)
	_manager.collect_fragment("coral")
	assert_signal_emitted(EventBus, "fragment_collected", "Sinal 'fragment_collected' deve ser emitido pelo EventBus")
	assert_signal_emitted_with_parameters(EventBus, "fragment_collected", ["coral"])

func test_coral_fragment_collection_unlocks_coral_fire_ability() -> void:
	watch_signals(EventBus)
	assert_false(_manager.is_ability_unlocked("coral_fire"), "Habilidade Coral Fire deve estar bloqueada inicialmente")
	
	_manager.collect_fragment("coral")
	
	assert_true(_manager.is_ability_unlocked("coral_fire"), "Habilidade Coral Fire deve ser desbloqueada")
	assert_signal_emitted(EventBus, "ability_unlocked", "Sinal 'ability_unlocked' deve ser emitido pelo EventBus")
	assert_signal_emitted_with_parameters(EventBus, "ability_unlocked", ["coral_fire"])

func test_duplicate_collection_is_idempotent() -> void:
	# Primeira coleta
	var success1 = _manager.collect_fragment("coral")
	assert_true(success1)
	
	# Monitora a partir daqui
	watch_signals(EventBus)
	
	# Segunda coleta
	var success2 = _manager.collect_fragment("coral")
	assert_false(success2, "Coleta duplicada deve retornar falso")
	assert_signal_not_emitted(EventBus, "fragment_collected", "Não deve emitir novo sinal de coleta")
	assert_signal_not_emitted(EventBus, "ability_unlocked", "Não deve emitir novo sinal de desbloqueio")

func test_blocked_ability_cannot_be_used() -> void:
	assert_false(_manager.is_ability_unlocked("coral_fire"), "Habilidade de início deve estar bloqueada")
	var success = _manager.use_ability("coral_fire", 0.0)
	assert_false(success, "Habilidade bloqueada não deve ser utilizável")

func test_unlocked_ability_execution_and_cooldown() -> void:
	# Desbloqueia
	_manager.collect_fragment("coral")
	assert_true(_manager.is_ability_unlocked("coral_fire"))
	
	# Uso 1 (tempo = 0.0s)
	var use1 = _manager.use_ability("coral_fire", 0.0)
	assert_true(use1, "Habilidade desbloqueada deve poder ser usada")
	
	# Uso 2 (tempo = 0.5s - dentro do cooldown de 1.5s)
	var use2 = _manager.use_ability("coral_fire", 0.5)
	assert_false(use2, "Habilidade em cooldown não deve poder ser usada")
	
	# Uso 3 (tempo = 2.0s - após cooldown de 1.5s)
	var use3 = _manager.use_ability("coral_fire", 2.0)
	assert_true(use3, "Habilidade deve poder ser usada novamente após o tempo de cooldown")
