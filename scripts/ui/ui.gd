extends RefCounted
## Funções auxiliares de interface compartilhadas por todas as fases.
## Uso: const UI = preload("res://scripts/ui/ui.gd")

const BG := Color("0f1420")
const PANEL := Color("1a2236")
const PANEL_LIGHT := Color("242f4a")
const ACCENT := Color("ffcc4d")
const GOOD := Color("5ad17a")
const BAD := Color("ff6b6b")
const TEXT := Color("e8ecf5")
const DIM := Color("8b95ad")
const PAPER := Color("e8dcb8")
const INK := Color("2b2418")


static func box(color: Color, radius: int = 10, border: Color = Color(0, 0, 0, 0), border_w: int = 0, margin: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(border_w)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	return sb


static func label(text: String, size: int = 20, color: Color = TEXT, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align as HorizontalAlignment
	return l


## Label com quebra de linha automática (ocupa a largura disponível).
static func wrap_label(text: String, size: int = 20, color: Color = TEXT) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func button(text: String, callback: Callable = Callable(), min_size: Vector2 = Vector2(0, 46), size: int = 20) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", box(PANEL_LIGHT, 8, DIM, 1, 12))
	b.add_theme_stylebox_override("hover", box(Color("34426a"), 8, ACCENT, 2, 12))
	b.add_theme_stylebox_override("pressed", box(Color("46568a"), 8, ACCENT, 2, 12))
	b.add_theme_stylebox_override("disabled", box(Color("171d2e"), 8, Color("2a3350"), 1, 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_disabled_color", DIM)
	b.focus_mode = Control.FOCUS_NONE
	if callback.is_valid():
		b.pressed.connect(callback)
	return b


## Pinta um botão como "ligado" (amarelo) ou "desligado".
static func style_toggle(b: Button, on: bool) -> void:
	var bg: Color = ACCENT if on else PANEL_LIGHT
	var hover: Color = Color("ffdd82") if on else Color("34426a")
	b.add_theme_stylebox_override("normal", box(bg, 8, DIM, 1, 12))
	b.add_theme_stylebox_override("hover", box(hover, 8, ACCENT, 2, 12))
	b.add_theme_stylebox_override("pressed", box(hover, 8, ACCENT, 2, 12))
	var fc: Color = INK if on else TEXT
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", fc)
	b.add_theme_color_override("font_pressed_color", fc)


static func panel(color: Color = PANEL, radius: int = 12, margin: int = 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color, radius, Color(0, 0, 0, 0), 0, margin))
	return p


static func hbox(sep: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func vbox(sep: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func spacer_h(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


## Remove e libera todos os filhos de um nó imediatamente.
static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()
