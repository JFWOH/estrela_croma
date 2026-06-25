# test_festival_micro_loop.gd
# Teste de cena focado na orquestração geral do micro-loop da Sprint 0.7.
extends GutTest

var _prologue: Node2D = null

func after_each() -> void:
	if is_instance_valid(_prologue):
		_prologue.free()
	# Limpa DialogueBox na raiz
	for child in get_tree().root.get_children():
		if child is DialogueBox:
			child.free()

func test_festival_to_sandbox_path_configuration() -> void:
	var scene_resource = load("res://scenes/levels/festival_prologue_stub.tscn")
	assert_not_null(scene_resource, "Cena do festival deve carregar")
	
	_prologue = scene_resource.instantiate()
	assert_eq(_prologue.next_scene_path, "res://scenes/core/playable_sandbox.tscn", "A transição padrão deve apontar para playable_sandbox.tscn")
