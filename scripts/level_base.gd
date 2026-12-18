extends Control
## Base de todas as fases.
## Cada fase herda deste script, define textos em _configure() e registra
## suas etapas (Callables) em _register_steps(). A base cuida da moldura da
## tela, dos diálogos, do avanço entre etapas e da tela de "fase concluída".

const UI = preload("res://scripts/ui/ui.gd")
const Cutscene = preload("res://scripts/ui/cutscene.gd")
const SceneArt = preload("res://scripts/ui/scene_art.gd")
const GuideFace = preload("res://scripts/ui/guide_face.gd")
const Data = preload("res://scripts/ui/characters.gd")

var level_index: int = 1
var level_title: String = ""
var level_subtitle: String = ""
## Quadros das cenas (ver cutscene.gd): [{"bg", "cast", "who", "text", "place"}, ...]
var intro_lines: Array = []
var outro_lines: Array = []
## Cenário usado como fundo do jogo e personagem que dá as instruções.
var backdrop: String = ""
var guide_id: String = "leibniz"
var guide: Control

var content: VBoxContainer
var instruction: Label
var feedback: Label
var footer: HBoxContainer
var step_label: Label

var _steps: Array[Callable] = []
var _step_i: int = -1


## Sobrescreva: define level_index, level_title, intro_lines, outro_lines...
func _configure() -> void:
	pass


## Sobrescreva: adicione Callables em _steps.
func _register_steps() -> void:
	pass


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_configure()
	_build_frame()
	_register_steps()
	say(intro_lines, _next_step)


func _build_frame() -> void:
	if backdrop != "":
		var art := SceneArt.new(backdrop)
		add_child(art)
		var dim := ColorRect.new()
		dim.color = Color(0.04, 0.06, 0.1, 0.80)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root := UI.vbox(8)
	margin.add_child(root)

	var top := UI.hbox(12)
	root.add_child(top)
	var title := UI.label("Fase %d  -  %s" % [level_index, level_title], 24, UI.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	top.add_child(title)
	step_label = UI.label("", 16, UI.DIM)
	top.add_child(step_label)
	top.add_child(UI.button("Menu", Game.go_menu, Vector2(90, 36), 16))

	# guia: personagem com balão de fala que mostra as instruções
	var irow := UI.hbox(0)
	root.add_child(irow)
	var pframe := PanelContainer.new()
	pframe.add_theme_stylebox_override("panel", UI.box(UI.PANEL_LIGHT, 14, UI.ACCENT, 3, 0))
	pframe.custom_minimum_size = Vector2(96, 96)
	irow.add_child(pframe)
	guide = GuideFace.new()
	guide.setup(guide_id)
	guide.custom_minimum_size = Vector2(90, 90)
	pframe.add_child(guide)
	var tail := Control.new()
	tail.custom_minimum_size = Vector2(16, 96)
	tail.draw.connect(func() -> void:
		tail.draw_colored_polygon(PackedVector2Array([Vector2(16, 30), Vector2(16, 62), Vector2(0, 46)]), Color("f7f1e1"))
	)
	irow.add_child(tail)
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", UI.box(Color("f7f1e1"), 16, Color("2b2418"), 3, 12))
	bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble.custom_minimum_size = Vector2(0, 96)
	irow.add_child(bubble)
	instruction = UI.wrap_label("", 17, Color("2b2418"))
	instruction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble.add_child(instruction)

	var content_panel := UI.panel(Color(UI.PANEL.r, UI.PANEL.g, UI.PANEL.b, 0.93), 12, 14)
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(content_panel)
	# rolagem: se o conteúdo for maior que a janela, o rodapé (Continuar) continua visível
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	content_panel.add_child(scroll)
	content = UI.vbox(10)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)

	feedback = UI.wrap_label("", 20)
	feedback.custom_minimum_size = Vector2(0, 30)
	root.add_child(feedback)

	footer = UI.hbox(10)
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.custom_minimum_size = Vector2(0, 46)
	root.add_child(footer)


# ---------------------------------------------------------------- fluxo

func _next_step() -> void:
	_step_i += 1
	UI.clear(content)
	UI.clear(footer)
	feedback.text = ""
	guide.set("mood", "neutral")
	if _step_i >= _steps.size():
		_finish()
		return
	step_label.text = "Etapa %d/%d" % [_step_i + 1, _steps.size()]
	_steps[_step_i].call()


func _finish() -> void:
	instruction.text = ""
	step_label.text = ""
	say(outro_lines, _show_complete)


func _show_complete() -> void:
	Game.complete_level(level_index)
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := UI.panel(UI.PANEL, 16, 30)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 16, UI.GOOD, 3, 30))
	center.add_child(p)
	var v := UI.vbox(14)
	v.custom_minimum_size = Vector2(520, 0)
	p.add_child(v)
	v.add_child(UI.label("Fase %d concluída!" % level_index, 34, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.wrap_label(level_subtitle, 20, UI.TEXT))
	var next_text := "Próxima fase" if level_index < Game.LEVELS.size() else "Ver o final"
	v.add_child(UI.button(next_text, Game.next_after.bind(level_index), Vector2(0, 54), 22))
	v.add_child(UI.button("Voltar ao menu", Game.go_menu, Vector2(0, 46), 18))


# ---------------------------------------------------------------- helpers

## Mostra falas [[quem, texto], ...]; chama cb ao terminar.
func say(lines: Array, cb: Callable) -> void:
	if lines.is_empty():
		cb.call()
		return
	var d = Cutscene.new(lines)
	add_child(d)
	d.finished.connect(cb)


func set_instruction(text: String) -> void:
	instruction.text = text
	guide.set("talking", true)
	get_tree().create_timer(clampf(text.length() * 0.018, 0.8, 3.0)).timeout.connect(func() -> void:
		if is_instance_valid(guide):
			guide.set("talking", false)
	)


## Troca o personagem que aparece no balão de instruções.
func set_guide(id: String) -> void:
	guide_id = id
	if guide:
		guide.setup(id)


func ok(text: String) -> void:
	guide.set("mood", "happy")
	feedback.add_theme_color_override("font_color", UI.GOOD)
	feedback.text = text


func bad(text: String) -> void:
	guide.set("mood", "sad")
	feedback.add_theme_color_override("font_color", UI.BAD)
	feedback.text = text


## Etapa concluída: mostra mensagem e o botão "Continuar".
func step_done(text: String = "Muito bem!") -> void:
	ok(text)
	UI.clear(footer)
	footer.add_child(UI.button("Continuar", _next_step, Vector2(200, 46), 20))


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout
