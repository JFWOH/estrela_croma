# test_dialogue_sequence.gd
# Testes unitários para o modelo de domínio de diálogo (DialogueLine e DialogueSequence).
extends GutTest

func test_dialogue_line_initialization() -> void:
	var conditions = {"rivalry_state": "hostile"}
	var line = DialogueLine.new("kael", "ola_mundo", "p1", "happy", conditions)
	
	assert_eq(line.speaker_id, "kael", "Speaker ID deve ser inicializado corretamente")
	assert_eq(line.text_key, "ola_mundo", "Text key deve ser inicializado corretamente")
	assert_eq(line.portrait_id, "p1", "Portrait ID deve ser inicializado corretamente")
	assert_eq(line.emotion, "happy", "Emotion deve ser inicializada corretamente")
	assert_eq(line.conditions["rivalry_state"], "hostile", "Conditions devem ser inicializadas corretamente")

func test_sequence_traversal_and_advance() -> void:
	var line1 = DialogueLine.new("kael", "dialogue_kael_1")
	var line2 = DialogueLine.new("lysia", "dialogue_lysia_1")
	
	var seq = DialogueSequence.new([line1, line2])
	
	# Estado inicial
	assert_true(seq.is_finished(), "Deve iniciar como finalizada/inativa antes do start")
	
	seq.start()
	assert_false(seq.is_finished(), "Não deve estar finalizada após o start")
	
	# Primeira linha
	var current = seq.get_current_line()
	assert_not_null(current, "Linha atual não deve ser nula")
	assert_eq(current.speaker_id, "kael", "Speaker correto da primeira linha")
	assert_eq(current.text_key, "dialogue_kael_1", "Texto correto da primeira linha")
	
	# Avança
	var advanced = seq.advance()
	assert_eq(advanced, line1, "Advance deve retornar a linha que acabou de ser lida")
	
	# Segunda linha
	current = seq.get_current_line()
	assert_not_null(current, "Segunda linha não deve ser nula")
	assert_eq(current.speaker_id, "lysia", "Speaker correto da segunda linha")
	
	# Avança segunda linha
	advanced = seq.advance()
	assert_eq(advanced, line2, "Advance deve retornar a segunda linha lida")
	
	# Fim da sequência
	assert_true(seq.is_finished(), "Sequência deve estar finalizada após avançar todas as linhas")
	assert_null(seq.get_current_line(), "Linha atual deve ser nula ao terminar")
	assert_null(seq.advance(), "Advance deve retornar nulo após o término")

func test_sequence_filtering_by_rivalry_state() -> void:
	var line1 = DialogueLine.new("kael", "texto_hostil", "", "", {"rivalry_state": "hostile"})
	var line2 = DialogueLine.new("kael", "texto_competitivo", "", "", {"rivalry_state": "competitive"})
	var line3 = DialogueLine.new("lysia", "texto_comum", "", "", {}) # Sem condições
	
	var seq = DialogueSequence.new([line1, line2, line3])
	
	# Filtra por estado de rivalidade 'hostile'
	seq.filter_by_context({"rivalry_state": "hostile"})
	seq.start()
	
	assert_false(seq.is_finished(), "Sequência não deve iniciar finalizada")
	assert_eq(seq.get_current_line().text_key, "texto_hostil", "Deve selecionar a linha de rivalidade hostil")
	seq.advance()
	
	assert_eq(seq.get_current_line().text_key, "texto_comum", "Deve selecionar a linha comum sem condições")
	seq.advance()
	assert_true(seq.is_finished(), "Sequência deve terminar após 2 linhas correspondentes")
	
	# Filtra por estado de rivalidade 'competitive'
	var seq2 = DialogueSequence.new([line1, line2, line3])
	seq2.filter_by_context({"rivalry_state": "competitive"})
	seq2.start()
	
	assert_eq(seq2.get_current_line().text_key, "texto_competitivo", "Deve selecionar a linha competitiva")
	seq2.advance()
	assert_eq(seq2.get_current_line().text_key, "texto_comum", "Deve selecionar a linha comum sem condições")
	seq2.advance()
	assert_true(seq2.is_finished())
