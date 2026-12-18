extends "res://scripts/level_base.gd"
## Fase 2 - Seria um computador capaz de escrever poesias?
## Ada Lovelace e a Máquina Analítica de Babbage. O jogador "programa" a
## máquina colocando cartões perfurados na ordem correta de execução.

var _puzzles: Array = []
var _pi: int = -1
var _cards: Array = []          # cartões do desafio, na ordem CORRETA de execução
var _display_order: Array = []  # ordem embaralhada em que aparecem disponíveis
var _seq: Array = []            # ids escolhidos pelo jogador, em ordem
var _avail_row: HBoxContainer
var _seq_row: HBoxContainer
var _trace: Label
var _done: bool = false


func _configure() -> void:
	level_index = 2
	backdrop = "workshop"
	guide_id = "ada"
	level_title = "Seria um computador capaz de escrever poesias?"
	level_subtitle = "Ada Lovelace escreveu o primeiro programa: uma sequência ordenada de instruções."
	intro_lines = [
		{"bg": "workshop", "cast": [], "who": "", "text": "Londres, 1843. Ada Lovelace é amiga do inventor Charles Babbage e, por isso, tem acesso à sua Máquina Analítica. A máquina ainda não foi construída por inteiro, mas seu projeto antecipa os computadores programáveis.", "place": "Londres, 1843"},
		{"bg": "workshop", "cast": [], "who": "", "text": "Napier também chegou a essa época. Fascinado pela possibilidade de uma máquina executar instruções, acredita que poderá usar esse conhecimento em seu mecanismo temporal."},
		{"bg": "workshop", "cast": ["ada", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Londres. A assinatura de Napier está próxima desta oficina.", "place": "Londres, 1843"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Ele procura uma forma de organizar instruções para que uma máquina execute operações em sequência. A Máquina Analítica de Babbage é o alvo.", "place": "A voz do Oráculo"},
		{"bg": "loom", "cast": ["babbage"], "xs": [0.2], "who": "babbage", "text": "Ada, a máquina lê cartões perfurados, como os do tear de Jacquard. Cada cartão é uma instrução.", "place": "O tear de Jacquard"},
		{"bg": "workshop", "cast": ["ada", "babbage"], "xs": [0.14, 0.86], "who": "ada", "text": "Então a ORDEM dos cartões é a receita! Um conjunto de passos bem definidos: um algoritmo.", "place": "Londres, 1843"},
		{"bg": "workshop", "cast": ["ada", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "É isso que Napier quer. Não basta ter os símbolos; ele precisa ensinar uma máquina a executar instruções."},
		{"bg": "ada_dream", "cast": ["ada"], "xs": [0.22], "who": "ada", "text": "E se a máquina manipula símbolos e não só números... quem sabe um dia ela componha música. Ou até poesia.", "place": "O sonho de Ada"},
		{"bg": "workshop", "cast": ["ada", "babbage"], "xs": [0.14, 0.86], "who": "babbage", "text": "Poesia? Minha máquina só calcula, Ada.", "place": "Londres, 1843"},
		{"bg": "workshop", "cast": ["ada", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Talvez seja melhor não subestimar as possibilidades dessa máquina."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Acompanhe o trabalho de Ada. A sequência de instruções precisa ser organizada corretamente. A interferência de Napier não pode comprometer o registro desse princípio.", "place": "A voz do Oráculo"},
		{"bg": "workshop", "cast": ["ada", "babbage"], "xs": [0.14, 0.86], "who": "ada", "text": "Por enquanto. Vamos escrever o programa: primeiro os parênteses, de dentro para fora. Coloque os cartões na ordem de execução.", "place": "Londres, 1843"},
	]
	outro_lines = [
		{"bg": "workshop", "cast": ["ada", "babbage"], "xs": [0.14, 0.86], "who": "babbage", "text": "A máquina executou cada passo exatamente na ordem que você definiu.", "place": "O primeiro programa"},
		{"bg": "workshop", "cast": ["ada", "babbage"], "xs": [0.14, 0.86], "who": "ada", "text": "A Máquina Analítica só faz o que sabemos ordenar que ela faça. Mas isso já é imenso: um algoritmo bem escrito serve para infinitos problemas."},
		{"bg": "workshop", "cast": ["ada", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Outra descoberta preservada. A máquina precisa de instruções, e a ordem delas faz toda a diferença."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Encontramos uma nova marca de Napier. Ele observou o funcionamento da Máquina Analítica, mas não conseguiu levar seus registros originais.", "place": "A voz do Oráculo"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Ele está reunindo as peças de alguma coisa. Primeiro a representação da informação, depois as instruções. O que falta?"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A próxima pista aponta para a lógica. Uma interferência foi detectada em um período no qual ideias matemáticas seriam relacionadas ao funcionamento de circuitos elétricos."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Então vamos atrás dessa tal lógica."},
		{"bg": "workshop", "cast": [], "who": "", "text": "O amuleto conduz Dotô a uma época em que a matemática começa a explicar como máquinas podem tomar decisões."},
	]


func _register_steps() -> void:
	_puzzles = [
		{
			"expr": "(3 + 4) × 2",
			"cards": [
				{"label": "Somar\n3 + 4", "kind": "set", "op": "+", "a": 3.0, "b": 4.0},
				{"label": "Multiplicar\npor 2", "kind": "apply", "op": "*", "a": 2.0},
			],
			"result": 14.0,
		},
		{
			"expr": "5 × (6 + 4) - 8",
			"cards": [
				{"label": "Somar\n6 + 4", "kind": "set", "op": "+", "a": 6.0, "b": 4.0},
				{"label": "Multiplicar\npor 5", "kind": "apply", "op": "*", "a": 5.0},
				{"label": "Subtrair\n8", "kind": "apply", "op": "-", "a": 8.0},
			],
			"result": 42.0,
		},
		{
			"expr": "8 × (7 + (12 + 78) ÷ 2)",
			"cards": [
				{"label": "Somar\n12 + 78", "kind": "set", "op": "+", "a": 12.0, "b": 78.0},
				{"label": "Dividir\npor 2", "kind": "apply", "op": "/", "a": 2.0},
				{"label": "Somar\n7", "kind": "apply", "op": "+", "a": 7.0},
				{"label": "Multiplicar\npor 8", "kind": "apply", "op": "*", "a": 8.0},
			],
			"result": 416.0,
		},
	]
	for i in range(_puzzles.size()):
		_steps.append(_step_puzzle)


func _step_puzzle() -> void:
	_pi += 1
	var pz: Dictionary = _puzzles[_pi]
	_cards = pz["cards"]
	_seq = []
	_done = false
	_display_order = range(_cards.size())
	# embaralha, garantindo que não comece já na ordem certa
	for attempt in range(10):
		_display_order.shuffle()
		if _display_order != range(_cards.size()):
			break

	set_instruction("Desafio %d de %d: programe a máquina para calcular a expressão. Clique nos cartões disponíveis para colocá-los na fita (1º passo, 2º passo...). Clique de novo num cartão da fita para devolvê-lo. A máquina guarda o resultado de cada passo e o usa no cartão seguinte." % [_pi + 1, _puzzles.size()])

	var expr := UI.label("Expressão:   " + str(pz["expr"]), 36, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(expr)
	content.add_child(UI.label("Cartões disponíveis", 16, UI.DIM))
	_avail_row = UI.hbox(12)
	_avail_row.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(_avail_row)
	content.add_child(UI.label("Fita da Máquina Analítica (ordem de execução)", 16, UI.DIM))
	_seq_row = UI.hbox(12)
	_seq_row.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(_seq_row)

	var btns := UI.hbox(10)
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(btns)
	btns.add_child(UI.button("Executar programa", _run, Vector2(240, 46), 20))
	btns.add_child(UI.button("Limpar fita", _clear_seq, Vector2(160, 46), 18))

	_trace = UI.wrap_label("", 16, UI.TEXT)
	_trace.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_trace)
	_refresh()


func _make_card(id: int, number: int) -> Button:
	var c: Dictionary = _cards[id]
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 138)
	b.focus_mode = Control.FOCUS_NONE
	var normal := UI.box(UI.PAPER, 6, Color("a89868"), 2, 6)
	var hover := UI.box(Color("f4eacb"), 6, UI.ACCENT, 3, 6)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("disabled", normal)

	var title: String = str(c["label"])
	if number > 0:
		title = "%dº passo\n%s" % [number, title]
	var l := UI.label(title, 17, UI.INK, HORIZONTAL_ALIGNMENT_CENTER)
	l.set_anchors_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 6
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)

	# furos do cartão perfurado (padrão derivado do texto do cartão)
	var canvas := Control.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pattern: int = hash(str(c["label"]))
	canvas.draw.connect(func() -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		for r in range(3):
			for k in range(8):
				var punched: bool = ((pattern >> (r * 8 + k)) & 1) == 1
				var pos := Vector2(w * (0.12 + 0.76 * k / 7.0), h * (0.66 + 0.12 * r))
				if punched:
					canvas.draw_circle(pos, 5.0, UI.INK)
				else:
					canvas.draw_arc(pos, 4.0, 0.0, TAU, 12, Color("a89868"), 1.0)
	)
	b.add_child(canvas)
	return b


func _empty_slot(n: int) -> Control:
	var p := UI.panel(Color("151b2c"), 6, 6)
	p.add_theme_stylebox_override("panel", UI.box(Color("151b2c"), 6, UI.DIM, 1, 6))
	p.custom_minimum_size = Vector2(150, 138)
	p.add_child(UI.label("%dº passo\n(vazio)" % n, 16, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	return p


func _refresh() -> void:
	UI.clear(_avail_row)
	UI.clear(_seq_row)
	for id in _display_order:
		if int(id) in _seq:
			continue
		var b := _make_card(int(id), 0)
		b.pressed.connect(_on_pick.bind(int(id)))
		_avail_row.add_child(b)
	if _avail_row.get_child_count() == 0:
		_avail_row.add_child(UI.label("(todos os cartões estão na fita)", 16, UI.DIM))
	for n in range(_cards.size()):
		if n < _seq.size():
			var b := _make_card(int(_seq[n]), n + 1)
			b.pressed.connect(_on_unpick.bind(int(_seq[n])))
			_seq_row.add_child(b)
		else:
			_seq_row.add_child(_empty_slot(n + 1))


func _on_pick(id: int) -> void:
	if _done:
		return
	_seq.append(id)
	_trace.text = ""
	feedback.text = ""
	_refresh()


func _on_unpick(id: int) -> void:
	if _done:
		return
	_seq.erase(id)
	_trace.text = ""
	feedback.text = ""
	_refresh()


func _clear_seq() -> void:
	if _done:
		return
	_seq = []
	_trace.text = ""
	feedback.text = ""
	_refresh()


func _apply(op: String, a: float, b: float) -> float:
	match op:
		"+":
			return a + b
		"-":
			return a - b
		"*":
			return a * b
		"/":
			return a / b if b != 0.0 else 0.0
	return 0.0


func _fmt(x: float) -> String:
	if is_equal_approx(x, roundf(x)):
		return str(int(roundf(x)))
	return "%.2f" % x


func _run() -> void:
	if _done:
		return
	if _seq.size() < _cards.size():
		bad("Coloque todos os cartões na fita antes de executar o programa.")
		return
	var acc: float = 0.0
	var lines: PackedStringArray = []
	for i in range(_seq.size()):
		var c: Dictionary = _cards[int(_seq[i])]
		if c["kind"] == "set":
			acc = _apply(str(c["op"]), float(c["a"]), float(c["b"]))
		else:
			acc = _apply(str(c["op"]), acc, float(c["a"]))
		lines.append("Passo %d: %s  =>  %s" % [i + 1, str(c["label"]).replace("\n", " "), _fmt(acc)])
	_trace.text = "   |   ".join(lines)

	var in_order: bool = true
	for i in range(_seq.size()):
		if int(_seq[i]) != i:
			in_order = false
	var expected: float = float(_puzzles[_pi]["result"])
	if in_order:
		_done = true
		step_done("Algoritmo correto! Resultado: %s. A ordem dos cartões é a receita." % _fmt(acc))
	else:
		bad("A máquina obedeceu, mas o resultado foi %s e a expressão vale %s. Dica: resolva primeiro os parênteses, de dentro para fora." % [_fmt(acc), _fmt(expected)])
