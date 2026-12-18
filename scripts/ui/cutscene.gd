extends Control
## Cena animada no estilo "Hades": cenário + retratos que deslizam para dentro
## da tela enquanto os personagens falam + caixa de fala com o nome.
##
## Recebe uma lista de quadros. Cada quadro é uma fala:
##   {
##     "bg": "study",                  # cenário (ver scene_art.gd)
##     "cast": ["leibniz", "bouvet"],  # personagens da cena
##     "xs": [0.3, 0.7],               # posição de cada um (0..1): < 0.5 = retrato à esquerda
##     "who": "leibniz",               # quem fala; "" = narração (legenda no alto, sem retratos)
##     "text": "...",
##     "place": "Hannover, 1701",      # faixa com local/data (opcional)
##   }
## Quadros seguidos com o mesmo cenário e elenco continuam na mesma cena; ao
## mudar, há um fade. Cada lado da tela comporta um retrato: quem fala entra
## deslizando e o interlocutor fica escurecido. Na narração os retratos saem.
## Clique, Espaço ou Enter avançam; "Pular cena" encerra tudo.

const UI = preload("res://scripts/ui/ui.gd")
const SceneArt = preload("res://scripts/ui/scene_art.gd")
const Portrait = preload("res://scripts/ui/portrait.gd")
const Data = preload("res://scripts/ui/characters.gd")

signal finished

var frames: Array = []
var _i: int = -1
var _key: String = ""
var _art: Control
var _art_layer: Control
var _portrait_layer: Control
var _box_layer: Control
var _slots: Dictionary = {"L": null, "R": null}
var _caption: PanelContainer
var _caption_label: Label
var _place_panel: PanelContainer
var _place_label: Label
var _fade: ColorRect
var _skip_btn: Button
var _typing_label: Label = null
var _speaker: String = ""
var _tween: Tween
var _busy: bool = true
var _done: bool = false


func _init(p_frames: Array = []) -> void:
	frames = p_frames


func _make_layer() -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var base := ColorRect.new()
	base.color = Color.BLACK
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	_art_layer = _make_layer()
	_portrait_layer = _make_layer()
	_box_layer = _make_layer()

	# legenda de narração (no alto)
	_caption = PanelContainer.new()
	_caption.add_theme_stylebox_override("panel", UI.box(Color(0.04, 0.05, 0.1, 0.9), 12, UI.DIM, 2, 16))
	_caption.anchor_left = 0.06
	_caption.anchor_right = 0.94
	_caption.anchor_top = 0.1
	_caption.anchor_bottom = 0.3
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.visible = false
	add_child(_caption)
	_caption_label = UI.wrap_label("", 22, UI.TEXT)
	_caption.add_child(_caption_label)

	# faixa com local e data
	_place_panel = PanelContainer.new()
	_place_panel.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0.62), 10, UI.ACCENT, 2, 10))
	_place_panel.position = Vector2(24, 18)
	_place_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_place_panel)
	_place_label = UI.label("", 21, UI.ACCENT)
	_place_panel.add_child(_place_label)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)

	_skip_btn = UI.button("Pular cena  >>", finish, Vector2(0, 34), 15)
	_skip_btn.anchor_left = 1.0
	_skip_btn.anchor_right = 1.0
	_skip_btn.offset_left = -170
	_skip_btn.offset_right = -16
	_skip_btn.offset_top = 14
	_skip_btn.offset_bottom = 48
	add_child(_skip_btn)

	var hint := UI.label("clique ou Espaço para continuar", 14, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_RIGHT)
	hint.anchor_left = 1.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -330
	hint.offset_right = -16
	hint.offset_top = -26
	hint.offset_bottom = -4
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)

	_next_frame()


# ------------------------------------------------------------------ fluxo

func finish() -> void:
	if _done:
		return
	_done = true
	if _tween:
		_tween.kill()
	finished.emit()
	queue_free()


func _scene_key(f: Dictionary) -> String:
	return "%s|%s|%s" % [f.get("bg", ""), str(f.get("cast", [])), str(f.get("xs", []))]


func _next_frame() -> void:
	_i += 1
	if _i >= frames.size():
		finish()
		return
	var f: Dictionary = frames[_i]
	var key: String = _scene_key(f)
	if key == _key:
		_show_frame()
		return
	_busy = true
	var first: bool = _key == ""
	_key = key
	var tw := create_tween()
	if not first:
		tw.tween_property(_fade, "color:a", 1.0, 0.25)
	tw.tween_callback(_build_scene.bind(f))
	tw.tween_property(_fade, "color:a", 0.0, 0.4)
	tw.tween_callback(_scene_ready)


func _build_scene(f: Dictionary) -> void:
	_clear_box()
	_caption.visible = false
	UI.clear(_art_layer)
	_art = SceneArt.new(str(f.get("bg", "study")))
	_art_layer.add_child(_art)
	UI.clear(_portrait_layer)
	_slots = {"L": null, "R": null}


func _scene_ready() -> void:
	_busy = false
	_show_frame()


func _clear_box() -> void:
	UI.clear(_box_layer)
	_typing_label = null


## Lado do retrato de quem fala: posição < 0.5 na cena = esquerda.
func _is_right(f: Dictionary, id: String) -> bool:
	var ids: Array = f.get("cast", [])
	var idx: int = ids.find(id)
	if idx < 0:
		return false
	var xs: Array = f.get("xs", [])
	if idx < xs.size():
		return float(xs[idx]) >= 0.5
	return idx % 2 == 1


func _focus_portrait(id: String, right: bool) -> void:
	var key: String = "R" if right else "L"
	var cur = _slots[key]
	if cur == null or not is_instance_valid(cur) or cur.id != id:
		if cur != null and is_instance_valid(cur):
			cur.slide_out()
		var p = Portrait.new()
		_portrait_layer.add_child(p)
		p.setup(id, right, get_viewport_rect().size)
		p.slide_in(false)
		_slots[key] = p
	for k in _slots.keys():
		var q = _slots[k]
		if q == null or not is_instance_valid(q):
			continue
		q.set_dim(k != key)
		q.talking = k == key


func _hide_portraits() -> void:
	for k in _slots.keys():
		var q = _slots[k]
		if q != null and is_instance_valid(q):
			q.slide_out()
		_slots[k] = null


func _show_frame() -> void:
	_clear_box()
	_caption.visible = false
	var f: Dictionary = frames[_i]
	var place: String = str(f.get("place", ""))
	if place != "":
		_place_label.text = place
		_place_panel.reset_size()
	_place_panel.visible = place != "" or _place_label.text != ""
	_speaker = str(f.get("who", ""))
	var text: String = str(f.get("text", ""))
	var label: Label
	if _speaker == "" or not Data.DATA.has(_speaker):
		_hide_portraits()
		_caption_label.text = text
		_caption.visible = true
		label = _caption_label
		_speaker = ""
	else:
		var right: bool = _is_right(f, _speaker)
		_focus_portrait(_speaker, right)
		label = _make_box(_speaker, text, right)
	_typing_label = label
	label.visible_ratio = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(label, "visible_ratio", 1.0, maxf(0.4, text.length() * 0.016))
	_tween.tween_callback(_on_typed)


func _on_typed() -> void:
	if _speaker == "":
		return
	for k in _slots.keys():
		var q = _slots[k]
		if q != null and is_instance_valid(q) and q.id == _speaker:
			q.talking = false


func _advance() -> void:
	if _busy:
		return
	if _typing_label != null and _typing_label.visible_ratio < 1.0:
		if _tween:
			_tween.kill()
		_typing_label.visible_ratio = 1.0
		_on_typed()
		return
	_next_frame()


# ------------------------------------------------------------------ caixa de fala

func _make_box(spk: String, text: String, right: bool) -> Label:
	var cfg: Dictionary = Data.get_cfg(spk)
	var accent := Color(str(cfg.get("accent", "ffcc4d")))
	var vs: Vector2 = get_viewport_rect().size
	var font: Font = ThemeDB.fallback_font
	var fs: int = 25
	var w: float = 700.0
	var inner: float = w - 56.0
	var ms: Vector2 = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, inner - 8.0, fs)
	var h: float = clampf(ms.y + 64.0, 120.0, 260.0)

	var b := Control.new()
	b.position = Vector2((vs.x - w) * 0.5, vs.y - h - 30.0)
	b.size = Vector2(w, h)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pivot_offset = Vector2(0.0 if not right else w, h)
	_box_layer.add_child(b)

	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UI.box(Color("fffaf0"), 18, accent, 5, 0))
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(panel)

	var lab := Label.new()
	lab.text = text
	lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab.add_theme_font_size_override("font_size", fs)
	lab.add_theme_color_override("font_color", UI.INK)
	lab.position = Vector2(28, 28)
	lab.size = Vector2(inner, h - 40.0)
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(lab)

	# rabinho do balão apontando para o retrato de quem fala
	var tail := Control.new()
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ty: float = h * 0.5
	var tx: float = 0.0 if not right else w
	var dir: float = -1.0 if not right else 1.0
	tail.draw.connect(func() -> void:
		var pts := PackedVector2Array([Vector2(tx - dir * 3.0, ty - 16.0), Vector2(tx - dir * 3.0, ty + 16.0), Vector2(tx + dir * 26.0, ty)])
		tail.draw_colored_polygon(pts, Color("fffaf0"))
		tail.draw_line(pts[0] + Vector2(dir * 3.0, 0), pts[2], accent, 5.0)
		tail.draw_line(pts[1] + Vector2(dir * 3.0, 0), pts[2], accent, 5.0)
	)
	b.add_child(tail)

	# plaquinha com o nome, no canto do lado de quem fala
	var nome: String = str(cfg.get("nome", spk))
	var tag_w: float = font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 34.0
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override("panel", UI.box(accent, 10, UI.INK, 3, 6))
	tag.position = Vector2(26.0 if not right else w - 26.0 - tag_w, -24)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lum: float = accent.r * 0.299 + accent.g * 0.587 + accent.b * 0.114
	tag.add_child(UI.label(nome, 22, UI.INK if lum > 0.5 else Color.WHITE))
	b.add_child(tag)

	b.scale = Vector2(0.85, 0.85)
	b.modulate.a = 0.0
	var pop := create_tween().set_parallel(true)
	pop.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(b, "modulate:a", 1.0, 0.12)
	return lab


# ------------------------------------------------------------------ entrada

func _input(event: InputEvent) -> void:
	var go: bool = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _skip_btn != null and _skip_btn.get_global_rect().has_point(event.position):
			return
		go = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			go = true
	if go:
		get_viewport().set_input_as_handled()
		_advance()
