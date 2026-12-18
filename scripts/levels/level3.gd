extends "res://scripts/level_base.gd"
## Fase 3 - Boole, Shannon e Grace Hopper: portas lógicas.
## Etapa 1: como transistores/chaves formam AND, OR e NOT.
## Etapas 2 a 6: ler uma equação booleana e encaixar os blocos lógicos no
## circuito para abrir a porta final.

const GATES := {"AND": 2, "OR": 2, "NOT": 1}

# ---- demonstração (etapa 1)
var _demo_mode: String = "AND"
var _demo_a: bool = false
var _demo_b: bool = false
var _demo_seen: Dictionary = {}   # modo -> {true: bool, false: bool}
var _demo_canvas: Control
var _demo_info: Label
var _demo_done: bool = false
var _demo_mode_buttons: Dictionary = {}

# ---- circuito (demais etapas)
var _puzzles: Array = []
var _pz_i: int = -1
var _root: Dictionary
var _pz: Dictionary
var _vals: Dictionary = {}
var _selected: String = ""
var _canvas: Control
var _palette: Dictionary = {}
var _leaf_buttons: Array = []     # [{"name": String, "btn": Button}]
var _slots: Array = []
var _door_open: bool = false
var _leaf_counter: int = 0
var _all_nodes: Array = []


func _configure() -> void:
	level_index = 3
	backdrop = "mark2"
	guide_id = "hopper"
	level_title = "Verdadeiro ou Falso"
	level_subtitle = "Boole, Shannon e Hopper: com portas lógicas, circuitos tomam decisões."
	intro_lines = [
		{"bg": "boole_study", "cast": [], "who": "", "text": "1854. George Boole publica As Leis do Pensamento: afirmações verdadeiras ou falsas podem ser combinadas com E, OU e NÃO, como se fossem contas.", "place": "Inglaterra, 1854"},
		{"bg": "boole_study", "cast": ["boole", "protagonista"], "xs": [0.16, 0.9], "who": "protagonista", "text": "O Oráculo detectou Napier nesta época. Ele parece interessado em algo que transforme raciocínios em operações físicas.", "place": "Inglaterra, 1854"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A álgebra de Boole e sua aplicação aos circuitos elétricos são fundamentais para a construção de computadores. Se Napier compreender esse princípio, estará mais perto de completar seu mecanismo.", "place": "A voz do Oráculo"},
		{"bg": "boole_study", "cast": ["boole"], "xs": [0.16], "who": "boole", "text": "Verdadeiro vale 1 e falso vale 0. Com somas e produtos posso calcular raciocínios inteiros!", "place": "Inglaterra, 1854"},
		{"bg": "boole_study", "cast": ["boole", "protagonista"], "xs": [0.16, 0.9], "who": "protagonista", "text": "Primeiro os números, depois as instruções e agora a lógica. Está ficando claro o que ele está tentando montar."},
		{"bg": "relays", "cast": [], "who": "", "text": "Em 1937, Claude Shannon percebeu que interruptores elétricos fazem exatamente a álgebra de Boole. Anos depois, a pioneira Grace Hopper usa essa lógica nos primeiros computadores.", "place": "Interruptores que pensam"},
		{"bg": "relays", "cast": ["hopper"], "xs": [0.12], "who": "hopper", "text": "Dentro do computador, tudo é decidido por pequenas peças que funcionam como interruptores: relés e, hoje, transistores."},
		{"bg": "relays", "cast": ["hopper", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Então uma máquina pode tomar decisões a partir de combinações de sinais?"},
		{"bg": "mark2", "cast": ["hopper"], "xs": [0.5], "who": "hopper", "text": "Ligando-os de certas maneiras, criamos blocos lógicos: AND (E), OR (OU) e NOT (NÃO). Vamos ver como eles funcionam.", "place": "Harvard, anos 1940"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A interferência está próxima. Acompanhe a demonstração e garanta que os circuitos sejam compreendidos corretamente.", "place": "A voz do Oráculo"},
	]
	outro_lines = [
		{"bg": "mark2", "cast": ["hopper"], "xs": [0.5], "who": "hopper", "text": "Cada programa que escrevemos vira, no fim, milhares de portas como estas abrindo e fechando.", "place": "Harvard, 1947"},
		{"bg": "bug_log", "cast": ["hopper"], "xs": [0.1], "who": "hopper", "text": "Aliás, em 1947 achamos uma mariposa presa num relé do Mark II. Colamos no diário: ‘primeiro caso real de bug encontrado’. Daí vem a palavra!", "place": "O diário do Mark II"},
		{"bg": "bug_log", "cast": ["hopper", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "A lógica está preservada. Napier não conseguiu alterar o desenvolvimento dos circuitos."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Mas há um problema. A assinatura temporal dele está se deslocando para um período de guerra. Ele procura uma máquina capaz de executar regras e processar informações de maneira sistemática.", "place": "A voz do Oráculo"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Uma máquina que siga instruções, use lógica e processe informações... Parece que estamos chegando perto do objetivo dele."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A próxima interferência está em Bletchley Park. Você precisa impedir que Napier interfira no trabalho de Alan Turing."},
		{"bg": "bug_log", "cast": [], "who": "", "text": "Dotô atravessa o portal. O som de máquinas e mensagens cifradas anuncia a próxima etapa."},
	]


func _register_steps() -> void:
	_steps.append(_step_demo)
	_puzzles = _make_puzzles()
	for i in range(_puzzles.size()):
		_steps.append(_step_puzzle)


# ------------------------------------------------------------ etapa 1: transistor

func _step_demo() -> void:
	set_instruction("Um transistor age como um interruptor. Em SÉRIE (um depois do outro) a corrente só passa se os dois estiverem ligados: é a porta AND. Em PARALELO (caminhos separados) basta um ligado: é a porta OR. O inversor faz o oposto da entrada: é a porta NOT. Teste cada modo ligando e desligando as chaves.")
	_demo_mode = "AND"
	_demo_a = false
	_demo_b = false
	_demo_seen = {}
	_demo_done = false
	_demo_mode_buttons = {}

	var modes := UI.hbox(10)
	modes.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(modes)
	for m in ["AND", "OR", "NOT"]:
		var label_text: String = {"AND": "Série  (AND)", "OR": "Paralelo  (OR)", "NOT": "Inversor  (NOT)"}[m]
		var b := UI.button(label_text, _set_demo_mode.bind(m), Vector2(200, 44), 19)
		modes.add_child(b)
		_demo_mode_buttons[m] = b

	var sw := UI.hbox(10)
	sw.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(sw)
	var ba := UI.button("Chave A: desligada", Callable(), Vector2(220, 44), 19)
	ba.pressed.connect(func() -> void:
		_demo_a = not _demo_a
		ba.text = "Chave A: " + ("LIGADA" if _demo_a else "desligada")
		UI.style_toggle(ba, _demo_a)
		_demo_update()
	)
	sw.add_child(ba)
	var bb := UI.button("Chave B: desligada", Callable(), Vector2(220, 44), 19)
	bb.pressed.connect(func() -> void:
		_demo_b = not _demo_b
		bb.text = "Chave B: " + ("LIGADA" if _demo_b else "desligada")
		UI.style_toggle(bb, _demo_b)
		_demo_update()
	)
	sw.add_child(bb)

	_demo_canvas = Control.new()
	_demo_canvas.custom_minimum_size = Vector2(0, 190)
	_demo_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_demo_canvas.draw.connect(_draw_demo)
	content.add_child(_demo_canvas)

	_demo_info = UI.label("", 18, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_demo_info)
	_set_demo_mode("AND")


func _set_demo_mode(m: String) -> void:
	_demo_mode = m
	for k in _demo_mode_buttons.keys():
		UI.style_toggle(_demo_mode_buttons[k], k == m)
	_demo_update()


func _demo_out() -> bool:
	match _demo_mode:
		"AND":
			return _demo_a and _demo_b
		"OR":
			return _demo_a or _demo_b
	return not _demo_a


func _demo_update() -> void:
	var out: bool = _demo_out()
	if not _demo_seen.has(_demo_mode):
		_demo_seen[_demo_mode] = {}
	_demo_seen[_demo_mode][out] = true

	var parts: PackedStringArray = []
	for m in ["AND", "OR", "NOT"]:
		var d: Dictionary = _demo_seen.get(m, {})
		parts.append("%s %s" % [m, "ok" if (d.has(true) and d.has(false)) else "..."])
	var explain: String = {
		"AND": "AND (série): a lâmpada só acende se A e B estiverem ligadas.",
		"OR": "OR (paralelo): a lâmpada acende se A ou B (ou ambas) estiverem ligadas.",
		"NOT": "NOT (inversor): a lâmpada acende quando A está DESLIGADA.",
	}[_demo_mode]
	_demo_info.text = explain + "\nVeja a lâmpada acesa e apagada em cada modo para concluir:   " + "   ".join(parts)
	_demo_canvas.queue_redraw()

	var all_ok: bool = true
	for m in ["AND", "OR", "NOT"]:
		var d2: Dictionary = _demo_seen.get(m, {})
		if not (d2.has(true) and d2.has(false)):
			all_ok = false
	if all_ok and not _demo_done:
		_demo_done = true
		step_done("Série = AND, paralelo = OR, inversor = NOT. Agora vamos montar circuitos de verdade!")


func _draw_line_c(c: Control, a: Vector2, b: Vector2, on: bool) -> void:
	c.draw_line(a, b, UI.GOOD if on else UI.DIM, 5.0)


func _draw_box_c(c: Control, center: Vector2, text: String, on: bool) -> void:
	var r := Rect2(center - Vector2(45, 26), Vector2(90, 52))
	c.draw_rect(r, UI.ACCENT if on else UI.PANEL_LIGHT, true)
	c.draw_rect(r, UI.DIM, false, 2.0)
	c.draw_string(ThemeDB.fallback_font, Vector2(r.position.x, center.y + 8), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, UI.INK if on else UI.TEXT)


func _draw_demo() -> void:
	var c: Control = _demo_canvas
	var w: float = c.size.x
	var cy: float = c.size.y * 0.5
	var out: bool = _demo_out()
	var bat := Vector2(w * 0.08, cy)
	var lamp := Vector2(w * 0.88, cy)

	c.draw_string(ThemeDB.fallback_font, bat + Vector2(-40, 40), "Bateria", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, UI.DIM)
	c.draw_circle(bat, 14, UI.GOOD)
	match _demo_mode:
		"AND":
			var ax: float = w * 0.35
			var bx: float = w * 0.6
			_draw_line_c(c, bat, Vector2(ax - 45, cy), true)
			_draw_box_c(c, Vector2(ax, cy), "A", _demo_a)
			_draw_line_c(c, Vector2(ax + 45, cy), Vector2(bx - 45, cy), _demo_a)
			_draw_box_c(c, Vector2(bx, cy), "B", _demo_b)
			_draw_line_c(c, Vector2(bx + 45, cy), lamp, _demo_a and _demo_b)
		"OR":
			var ax2: float = w * 0.45
			var ty: float = cy - 48
			var by: float = cy + 48
			var sx: float = w * 0.22
			var mx: float = w * 0.68
			_draw_line_c(c, bat, Vector2(sx, cy), true)
			_draw_line_c(c, Vector2(sx, ty), Vector2(sx, by), true)
			_draw_line_c(c, Vector2(sx, ty), Vector2(ax2 - 45, ty), true)
			_draw_box_c(c, Vector2(ax2, ty), "A", _demo_a)
			_draw_line_c(c, Vector2(ax2 + 45, ty), Vector2(mx, ty), _demo_a)
			_draw_line_c(c, Vector2(sx, by), Vector2(ax2 - 45, by), true)
			_draw_box_c(c, Vector2(ax2, by), "B", _demo_b)
			_draw_line_c(c, Vector2(ax2 + 45, by), Vector2(mx, by), _demo_b)
			_draw_line_c(c, Vector2(mx, ty), Vector2(mx, cy), _demo_a)
			_draw_line_c(c, Vector2(mx, by), Vector2(mx, cy), _demo_b)
			_draw_line_c(c, Vector2(mx, cy), lamp, _demo_a or _demo_b)
		"NOT":
			var ax3: float = w * 0.33
			var nx: float = w * 0.6
			_draw_line_c(c, bat, Vector2(ax3 - 45, cy), true)
			_draw_box_c(c, Vector2(ax3, cy), "A", _demo_a)
			_draw_line_c(c, Vector2(ax3 + 45, cy), Vector2(nx - 45, cy), _demo_a)
			_draw_box_c(c, Vector2(nx, cy), "NOT", out)
			_draw_line_c(c, Vector2(nx + 45, cy), lamp, out)
	c.draw_circle(lamp, 30, UI.ACCENT if out else Color("2a3350"))
	c.draw_arc(lamp, 30, 0, TAU, 32, UI.DIM, 2.0)
	c.draw_string(ThemeDB.fallback_font, lamp + Vector2(-40, 56), "Lâmpada", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, UI.DIM)


# ------------------------------------------------------------ etapas de circuito

func _in(n: String) -> Dictionary:
	return {"t": "in", "name": n}


func _g(n: int, kids: Array) -> Dictionary:
	return {"t": "gate", "n": n, "kids": kids, "placed": "", "val": null}


func _make_puzzles() -> Array:
	return [
		{
			"eq": "S = A AND B",
			"read": "(A e B)",
			"inputs": ["A", "B"],
			"build": func() -> Dictionary: return _g(2, [_in("A"), _in("B")]),
			"fn": func(v: Dictionary) -> bool: return v["A"] and v["B"],
		},
		{
			"eq": "S = A OR (NOT B)",
			"read": "(A ou não B)",
			"inputs": ["A", "B"],
			"build": func() -> Dictionary: return _g(2, [_in("A"), _g(1, [_in("B")])]),
			"fn": func(v: Dictionary) -> bool: return v["A"] or (not v["B"]),
		},
		{
			"eq": "S = (NOT (A AND B)) OR C",
			"read": "(não (A e B)) ou C",
			"inputs": ["A", "B", "C"],
			"build": func() -> Dictionary: return _g(2, [_g(1, [_g(2, [_in("A"), _in("B")])]), _in("C")]),
			"fn": func(v: Dictionary) -> bool: return (not (v["A"] and v["B"])) or v["C"],
		},
		{
			"eq": "S = (A OR B) AND (NOT C)",
			"read": "(A ou B) e (não C)",
			"inputs": ["A", "B", "C"],
			"build": func() -> Dictionary: return _g(2, [_g(2, [_in("A"), _in("B")]), _g(1, [_in("C")])]),
			"fn": func(v: Dictionary) -> bool: return (v["A"] or v["B"]) and (not v["C"]),
		},
		{
			"eq": "S = (A AND B) OR ((NOT A) AND C)",
			"read": "(A e B) ou ((não A) e C)   [um seletor: se A então B, senão C]",
			"inputs": ["A", "B", "C"],
			"build": func() -> Dictionary: return _g(2, [_g(2, [_in("A"), _in("B")]), _g(2, [_g(1, [_in("A")]), _in("C")])]),
			"fn": func(v: Dictionary) -> bool: return (v["A"] and v["B"]) or ((not v["A"]) and v["C"]),
		},
	]


func _step_puzzle() -> void:
	_pz_i += 1
	_pz = _puzzles[_pz_i]
	_root = _pz["build"].call()
	_vals = {}
	for n in _pz["inputs"]:
		_vals[n] = false
	_selected = ""
	_door_open = false
	_slots = []
	_leaf_buttons = []
	_all_nodes = []

	set_instruction("Circuito %d de %d. Leia a equação: AND = E, OR = OU, NOT = NÃO. Escolha um bloco lógico na barra e clique num encaixe do circuito (blocos de 2 entradas só encaixam onde chegam 2 fios; o NOT, onde chega 1). Clique num encaixe preenchido para esvaziá-lo. Teste com as chaves à esquerda e, quando achar que está certo, peça para abrir a porta." % [_pz_i + 1, _puzzles.size()])

	var eq_label := UI.wrap_label("%s      lê-se: %s" % [_pz["eq"], _pz["read"]], 24, UI.ACCENT)
	eq_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(eq_label)

	var bar := UI.hbox(10)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(bar)
	bar.add_child(UI.label("Blocos:", 18, UI.DIM))
	_palette = {}
	for g in ["AND", "OR", "NOT"]:
		var b := UI.button("%s  (%d entrada%s)" % [g, GATES[g], "s" if GATES[g] > 1 else ""], _on_palette.bind(g), Vector2(190, 42), 18)
		bar.add_child(b)
		_palette[g] = b
	bar.add_child(UI.button("Limpar circuito", _reset_circuit, Vector2(170, 42), 16))

	_canvas = Control.new()
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.custom_minimum_size = Vector2(0, 250)
	_canvas.draw.connect(_draw_circuit)
	_canvas.resized.connect(_place_nodes)
	content.add_child(_canvas)

	_leaf_counter = 0
	_layout_node(_root)
	_create_buttons(_root)

	footer.add_child(UI.button("Testar circuito e abrir a porta", _test, Vector2(360, 46), 20))
	_refresh_values()
	_place_nodes.call_deferred()


func _on_palette(g: String) -> void:
	_selected = "" if _selected == g else g
	for k in _palette.keys():
		UI.style_toggle(_palette[k], k == _selected)
	if _selected != "":
		feedback.text = ""


func _reset_circuit() -> void:
	if _door_open:
		return
	for n in _slots:
		n["placed"] = ""
		_style_slot(n)
	_refresh_values()


func _layout_node(node: Dictionary) -> void:
	_all_nodes.append(node)
	if node["t"] == "in":
		node["col"] = 0
		node["row"] = float(_leaf_counter)
		_leaf_counter += 1
		return
	var maxc: int = 0
	var sum: float = 0.0
	for k in node["kids"]:
		_layout_node(k)
		maxc = maxi(maxc, int(k["col"]))
		sum += float(k["row"])
	node["col"] = maxc + 1
	node["row"] = sum / float(node["kids"].size())


func _create_buttons(node: Dictionary) -> void:
	if node["t"] == "in":
		var nm: String = node["name"]
		var b := UI.button("", Callable(), Vector2(92, 52), 20)
		b.pressed.connect(_on_leaf.bind(nm))
		node["btn"] = b
		_canvas.add_child(b)
		_leaf_buttons.append({"name": nm, "btn": b})
		_style_leaf(b, nm)
		return
	for k in node["kids"]:
		_create_buttons(k)
	var size_v: Vector2 = Vector2(120, 62) if int(node["n"]) == 2 else Vector2(120, 52)
	var sb := UI.button("", _on_slot.bind(node), size_v, 20)
	node["btn"] = sb
	_canvas.add_child(sb)
	_slots.append(node)
	_style_slot(node)


func _style_leaf(b: Button, nm: String) -> void:
	var on: bool = bool(_vals[nm])
	b.text = "%s = %d" % [nm, 1 if on else 0]
	UI.style_toggle(b, on)


func _style_slot(node: Dictionary) -> void:
	var b: Button = node["btn"]
	var placed: String = node["placed"]
	if placed == "":
		b.text = "?  (%d ent.)" % int(node["n"])
		UI.style_toggle(b, false)
		b.add_theme_stylebox_override("normal", UI.box(Color("151b2c"), 8, UI.ACCENT, 2, 12))
	else:
		b.text = placed
		UI.style_toggle(b, true)


func _on_leaf(nm: String) -> void:
	_vals[nm] = not bool(_vals[nm])
	for e in _leaf_buttons:
		if e["name"] == nm:
			_style_leaf(e["btn"], nm)
	_refresh_values()


func _on_slot(node: Dictionary) -> void:
	if _door_open:
		return
	if _selected == "":
		if node["placed"] != "":
			node["placed"] = ""
			_style_slot(node)
			_refresh_values()
		else:
			bad("Escolha primeiro um bloco lógico na barra acima e depois clique no encaixe.")
		return
	if int(GATES[_selected]) != int(node["n"]):
		bad("O bloco %s tem %d entrada(s), mas esse encaixe recebe %d fio(s). Não encaixa!" % [_selected, GATES[_selected], node["n"]])
		return
	node["placed"] = _selected
	feedback.text = ""
	_style_slot(node)
	_refresh_values()


## Posiciona os botões na tela (colunas por profundidade, linhas por folha).
func _place_nodes() -> void:
	if _canvas == null or not is_instance_valid(_canvas) or _root.is_empty():
		return
	var w: float = _canvas.size.x
	var h: float = _canvas.size.y
	if w < 10.0:
		return
	var total_cols: int = int(_root["col"]) + 2
	for node in _all_nodes:
		var b: Button = node["btn"]
		b.size = b.custom_minimum_size
		var x: float = 70.0 + float(node["col"]) * (w - 230.0) / float(total_cols - 1)
		var y: float = 34.0 + float(node["row"]) * (h - 68.0) / maxf(float(_leaf_counter - 1), 1.0)
		node["pos"] = Vector2(x, y)
		b.position = Vector2(x, y) - b.size * 0.5
	_canvas.queue_redraw()


func _compute(node: Dictionary, vals: Dictionary) -> Variant:
	if node["t"] == "in":
		return vals[node["name"]]
	var ks: Array = []
	var complete: bool = node["placed"] != ""
	for c in node["kids"]:
		var r: Variant = _compute(c, vals)
		if r == null:
			complete = false
		ks.append(r)
	if not complete:
		return null
	match node["placed"]:
		"AND":
			return bool(ks[0]) and bool(ks[1])
		"OR":
			return bool(ks[0]) or bool(ks[1])
	return not bool(ks[0])


func _refresh_values() -> void:
	for node in _all_nodes:
		node["val"] = _compute(node, _vals)
	if _canvas:
		_canvas.queue_redraw()


func _wire_color(v: Variant) -> Color:
	if v == null:
		return Color("2f3957")
	return UI.GOOD if bool(v) else UI.DIM


func _draw_circuit() -> void:
	if _root.is_empty():
		return
	for node in _all_nodes:
		if node["t"] != "gate" or not node.has("pos"):
			continue
		for k in node["kids"]:
			if not k.has("pos"):
				continue
			var kb: Button = k["btn"]
			var nb: Button = node["btn"]
			var a: Vector2 = Vector2(k["pos"].x + kb.size.x * 0.5, k["pos"].y)
			var b: Vector2 = Vector2(node["pos"].x - nb.size.x * 0.5, node["pos"].y)
			var mid: float = (a.x + b.x) * 0.5
			var col: Color = _wire_color(k["val"])
			_canvas.draw_polyline(PackedVector2Array([a, Vector2(mid, a.y), Vector2(mid, b.y), b]), col, 4.0)
	# saída -> porta final
	if not _root.has("pos"):
		return
	var rb: Button = _root["btn"]
	var out_a: Vector2 = Vector2(_root["pos"].x + rb.size.x * 0.5, _root["pos"].y)
	var door := Rect2(Vector2(_canvas.size.x - 120.0, _canvas.size.y * 0.5 - 70.0), Vector2(80, 140))
	var out_b: Vector2 = Vector2(door.position.x, _root["pos"].y)
	_canvas.draw_polyline(PackedVector2Array([out_a, Vector2((out_a.x + out_b.x) * 0.5, out_a.y), Vector2((out_a.x + out_b.x) * 0.5, out_b.y), out_b]), _wire_color(_root["val"]), 4.0)
	var door_color: Color = UI.GOOD if _door_open else Color("6b4a2b")
	_canvas.draw_rect(door, door_color, true)
	_canvas.draw_rect(door, UI.DIM, false, 3.0)
	if _door_open:
		_canvas.draw_rect(Rect2(door.position + Vector2(12, 12), door.size - Vector2(24, 24)), Color("0f1420"), true)
	_canvas.draw_string(ThemeDB.fallback_font, door.position + Vector2(-30, door.size.y + 22), "PORTA FINAL", HORIZONTAL_ALIGNMENT_CENTER, door.size.x + 60.0, 16, UI.DIM)
	var lamp_on: bool = _root["val"] != null and bool(_root["val"])
	_canvas.draw_circle(door.position + Vector2(door.size.x * 0.5, -16), 10, UI.ACCENT if lamp_on else Color("2a3350"))


func _all_placed(node: Dictionary) -> bool:
	if node["t"] == "in":
		return true
	if node["placed"] == "":
		return false
	for k in node["kids"]:
		if not _all_placed(k):
			return false
	return true


func _test() -> void:
	if _door_open:
		return
	if not _all_placed(_root):
		bad("Ainda há encaixes vazios. Preencha todos os blocos do circuito.")
		return
	var names: Array = _pz["inputs"]
	var n: int = names.size()
	for mask in range(1 << n):
		var v: Dictionary = {}
		var desc: PackedStringArray = []
		for i in range(n):
			var on: bool = ((mask >> i) & 1) == 1
			v[names[i]] = on
			desc.append("%s=%d" % [names[i], 1 if on else 0])
		var got: bool = bool(_compute(_root, v))
		var want: bool = _pz["fn"].call(v)
		if got != want:
			bad("Com %s o circuito dá %d, mas a equação pede %d. Revise os blocos." % [", ".join(desc), 1 if got else 0, 1 if want else 0])
			return
	_door_open = true
	_canvas.queue_redraw()
	UI.clear(footer)
	step_done("A porta se abriu! O circuito funciona para todas as combinações de entradas.")
