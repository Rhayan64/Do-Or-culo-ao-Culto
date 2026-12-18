extends Control
## Menu principal com seleção de fases.

const UI = preload("res://scripts/ui/ui.gd")
const SceneArt = preload("res://scripts/ui/scene_art.gd")
const Portrait = preload("res://scripts/ui/portrait.gd")

var _list: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	add_child(SceneArt.new("binary_rain"))
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.08, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_add_char("leibniz", false)
	_add_char("ada", true)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var v := UI.vbox(12)
	v.custom_minimum_size = Vector2(760, 0)
	center.add_child(v)

	v.add_child(UI.label("DO ORÁCULO AO CULTO", 52, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label("Uma viagem pela história da computação", 22, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.spacer_h(10))

	_list = UI.vbox(8)
	v.add_child(_list)

	var bottom := UI.hbox(10)
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(bottom)
	bottom.add_child(UI.button("Liberar todas as fases", _on_unlock_all, Vector2(0, 38), 15))
	bottom.add_child(UI.button("Reiniciar progresso", _on_reset, Vector2(0, 38), 15))
	if not OS.has_feature("web"):
		bottom.add_child(UI.button("Sair", get_tree().quit, Vector2(0, 38), 15))

	_refresh()


func _add_char(id: String, right: bool) -> void:
	var p = Portrait.new()
	add_child(p)
	p.setup(id, right, Vector2(1280.0, 720.0), 560.0)
	p.home.x += 70.0 if right else -70.0   # parte do retrato fica fora da tela
	p.show_now()


func _refresh() -> void:
	UI.clear(_list)
	for i in range(Game.LEVELS.size()):
		var n: int = i + 1
		var info: Dictionary = Game.LEVELS[i]
		var b := UI.button("Fase %d  -  %s\n%s" % [n, info["title"], info["sub"]], Callable(), Vector2(0, 66), 19)
		b.disabled = n > Game.unlocked
		if not b.disabled:
			b.pressed.connect(Game.go_to_level.bind(n))
		_list.add_child(b)


func _on_unlock_all() -> void:
	Game.unlock_all()
	_refresh()


func _on_reset() -> void:
	Game.reset_progress()
	_refresh()
