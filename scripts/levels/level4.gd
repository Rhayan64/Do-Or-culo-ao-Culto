extends "res://scripts/level_base.gd"
## Fase 4 - A Guerra: Alan Turing e a máquina de Turing.
## Etapa 1: operar uma máquina de Turing simples (inverter bits) seguindo a
## tabela de regras. Etapas 2 a 4: controlar o cabeçote para decifrar
## mensagens criptografadas (cifra de César com chaves diferentes).

const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
## [mensagem em claro, deslocamento usado para cifrar]
const MESSAGES: Array = [["PAZ", 3], ["NAVIO", 5], ["ENIGMA", 7]]

var _tape: Array = []      # [{"sym": String, "orig": String}]
var _head: int = 0
var _tape_box: HBoxContainer
var _msg_i: int = -1
var _decode_active: bool = false
var _plain: String = ""

# etapa 1
var _sel_write: String = ""
var _sel_move: String = ""
var _write_buttons: Dictionary = {}
var _move_buttons: Dictionary = {}
var _rule_rows: Array = []
var _halted: bool = false


func _configure() -> void:
	level_index = 4
	backdrop = "hut"
	guide_id = "turing"
	level_title = "A Guerra"
	level_subtitle = "Turing mostrou que uma fita, um cabeçote e regras bastam para computar."
	intro_lines = [
		{"bg": "bletchley_night", "cast": [], "who": "", "text": "1939. Segunda Guerra Mundial. Em Bletchley Park, na Inglaterra, criptoanalistas tentam ler as mensagens secretas dos alemães, cifradas pela máquina Enigma. Entre eles está Alan Turing.", "place": "Bletchley Park, 1939"},
		{"bg": "bletchley_night", "cast": ["protagonista"], "xs": [0.12], "who": "protagonista", "text": "A energia temporal de Napier está muito mais forte aqui. Ele deve ter percebido que esta máquina representa um avanço importante."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Turing desenvolveu um modelo teórico fundamental para compreender o que é computar. Não permita que Napier interfira em seus registros ou nas mensagens que precisam ser analisadas.", "place": "A voz do Oráculo"},
		{"bg": "hut", "cast": ["turing"], "xs": [0.1], "who": "turing", "text": "Em 1936 eu imaginei uma máquina abstrata: uma fita infinita dividida em células, um cabeçote que lê e escreve símbolos e uma tabela de regras.", "place": "A cabana de Turing"},
		{"bg": "hut", "cast": ["turing"], "xs": [0.1], "who": "turing", "text": "A cada passo, ela olha o símbolo sob o cabeçote e, conforme a regra, escreve outro símbolo, move-se para a esquerda ou para a direita e muda de estado."},
		{"bg": "hut", "cast": ["turing", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Uma máquina que segue regras bem definidas para processar informações. É exatamente o que Napier está procurando."},
		{"bg": "hut", "cast": ["turing"], "xs": [0.1], "who": "turing", "text": "Parece simples, mas ela pode calcular qualquer coisa que seja calculável. Vamos treinar com uma regra simples e depois decodificar mensagens interceptadas."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Napier está observando os procedimentos de decodificação. Precisamos garantir que o trabalho seja concluído e que a máquina siga suas regras corretamente.", "place": "A voz do Oráculo"},
	]
	outro_lines = [
		{"bg": "bletchley_dawn", "cast": ["turing"], "xs": [0.5], "who": "turing", "text": "Mensagens decifradas! E repare: a mesma máquina, com outra tabela de regras, resolve outro problema.", "place": "Bletchley Park, amanhecer"},
		{"bg": "bletchley_dawn", "cast": ["turing"], "xs": [0.5], "who": "turing", "text": "Isso me levou à ideia de uma máquina universal, que lê a tabela de regras de outra máquina como se fosse dado. É o princípio de todo computador programável."},
		{"bg": "bletchley_dawn", "cast": ["turing", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Conseguimos. A capacidade de executar instruções e processar informações está preservada."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Dotô, localizei a origem do deslocamento temporal. Napier não está mais tentando encontrar descobertas isoladas. Ele está reunindo tudo o que observou para construir um mecanismo.", "place": "A voz do Oráculo"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Onde ele está?"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Em uma lavanderia. Os registros indicam uma reunião clandestina envolvendo três indivíduos e uma homenagem a John von Neumann."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Uma lavanderia? Depois de atravessar séculos de história, é lá que vamos encontrar o esconderijo?"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "É o que os dados indicam."},
		{"bg": "bletchley_dawn", "cast": [], "who": "", "text": "Dotô atravessa o portal. O último rastro de Napier o conduz a uma lavanderia aparentemente comum."},
	]


func _register_steps() -> void:
	_steps.append(_step_flip)
	for i in range(MESSAGES.size()):
		_steps.append(_step_decode)


# ------------------------------------------------------------ fita

func _build_tape_view() -> void:
	_tape_box = UI.hbox(6)
	_tape_box.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(_tape_box)


func _refresh_tape() -> void:
	UI.clear(_tape_box)
	for i in range(_tape.size()):
		var is_head: bool = i == _head
		var col := UI.vbox(2)
		col.add_child(UI.label("v" if is_head else " ", 22, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
		var p := PanelContainer.new()
		var border: Color = UI.ACCENT if is_head else UI.DIM
		p.add_theme_stylebox_override("panel", UI.box(UI.PANEL_LIGHT if not is_head else Color("3a3a22"), 6, border, 4 if is_head else 1, 4))
		p.custom_minimum_size = Vector2(76, 84)
		var cv := UI.vbox(0)
		var main_text: String = str(_tape[i]["sym"])
		var main := UI.label(main_text, 34, UI.ACCENT if is_head else UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		cv.add_child(main)
		var orig: String = str(_tape[i]["orig"])
		var sub_text: String = ("cifrado: " + orig) if orig != "" and orig != main_text else " "
		cv.add_child(UI.label(sub_text, 11, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
		p.add_child(cv)
		col.add_child(p)
		col.add_child(UI.label(str(i + 1), 12, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
		_tape_box.add_child(col)


# ------------------------------------------------------------ etapa 1: inversor

func _step_flip() -> void:
	set_instruction("A máquina está no estado INVERTER. Siga a tabela de regras: leia o símbolo sob o cabeçote (v), escolha o que ESCREVER e para onde MOVER, e clique em 'Executar passo'. Objetivo: inverter todos os bits da fita (1 vira 0 e 0 vira 1). O símbolo _ marca célula vazia.")
	_decode_active = false
	_halted = false
	_sel_write = ""
	_sel_move = ""
	_tape = []
	for s in ["1", "0", "1", "1", "_"]:
		_tape.append({"sym": s, "orig": ""})
	_head = 0
	_build_tape_view()
	_refresh_tape()

	# tabela de regras
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 4)
	var center := CenterContainer.new()
	center.add_child(grid)
	content.add_child(center)
	for h in ["Estado", "Se ler", "Escrever", "Mover", "Novo estado"]:
		grid.add_child(UI.label(h, 17, UI.ACCENT))
	_rule_rows = []
	var rules: Array = [
		["INVERTER", "0", "1", "Direita", "INVERTER"],
		["INVERTER", "1", "0", "Direita", "INVERTER"],
		["INVERTER", "_", "_", "Parar", "FIM"],
	]
	for r in rules:
		var row_labels: Array = []
		for cell in r:
			var l := UI.label(str(cell), 18, UI.TEXT)
			grid.add_child(l)
			row_labels.append(l)
		_rule_rows.append({"read": str(r[1]), "labels": row_labels})
	_highlight_rule()

	# controles
	var wr := UI.hbox(8)
	wr.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(wr)
	wr.add_child(UI.label("Escrever:", 18, UI.DIM))
	_write_buttons = {}
	for s in ["0", "1", "_"]:
		var b := UI.button(s, _on_sel_write.bind(s), Vector2(70, 44), 22)
		wr.add_child(b)
		_write_buttons[s] = b
	var mv := UI.hbox(8)
	mv.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(mv)
	mv.add_child(UI.label("Mover:", 18, UI.DIM))
	_move_buttons = {}
	for m in ["Esquerda", "Direita", "Parar"]:
		var b2 := UI.button(m, _on_sel_move.bind(m), Vector2(130, 44), 19)
		mv.add_child(b2)
		_move_buttons[m] = b2
	var go := UI.hbox(8)
	go.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(go)
	go.add_child(UI.button("Executar passo", _exec_step, Vector2(240, 48), 21))


func _highlight_rule() -> void:
	var cur: String = str(_tape[_head]["sym"])
	for r in _rule_rows:
		var active: bool = r["read"] == cur and not _halted
		for l in r["labels"]:
			(l as Label).add_theme_color_override("font_color", UI.ACCENT if active else UI.TEXT)


func _on_sel_write(s: String) -> void:
	_sel_write = s
	for k in _write_buttons.keys():
		UI.style_toggle(_write_buttons[k], k == s)


func _on_sel_move(m: String) -> void:
	_sel_move = m
	for k in _move_buttons.keys():
		UI.style_toggle(_move_buttons[k], k == m)


func _exec_step() -> void:
	if _halted:
		return
	var cur: String = str(_tape[_head]["sym"])
	var want_w: String = ""
	var want_m: String = ""
	match cur:
		"0":
			want_w = "1"
			want_m = "Direita"
		"1":
			want_w = "0"
			want_m = "Direita"
		_:
			want_w = "_"
			want_m = "Parar"
	if _sel_write != want_w or _sel_move != want_m:
		bad("Não é o que a tabela manda. Ao ler '%s' no estado INVERTER: escrever '%s' e mover para %s." % [cur, want_w, want_m])
		return
	_tape[_head]["sym"] = want_w
	feedback.text = ""
	if want_m == "Parar":
		_halted = true
		_refresh_tape()
		_highlight_rule()
		step_done("A máquina parou no estado FIM. Fita invertida: 0100. Você acabou de executar um programa!")
		return
	_head += 1
	ok("Passo executado.")
	_refresh_tape()
	_highlight_rule()


# ------------------------------------------------------------ etapas 2-4: decodificação

func _step_decode() -> void:
	_msg_i += 1
	var info: Array = MESSAGES[_msg_i]
	_plain = str(info[0])
	var shift: int = int(info[1])
	_decode_active = true

	var extra: String = ""
	if _msg_i == 1:
		extra = " Atenção: a chave mudou, como a Enigma que muda de configuração todos os dias!"
	set_instruction("Mensagem interceptada %d de %d. Cada letra foi deslocada %d posições à frente no alfabeto. A chave abaixo mostra a letra original (linha de baixo) de cada letra cifrada (linha de cima). Mova o cabeçote e escreva a letra original em cada célula (use os botões ou o teclado: setas e letras).%s" % [_msg_i + 1, MESSAGES.size(), shift, extra])

	# chave da máquina (tabela de regras)
	var key := UI.vbox(2)
	key.add_child(_key_row("Cifrado:", shift, true))
	key.add_child(_key_row("Original:", shift, false))
	var kc := CenterContainer.new()
	kc.add_child(key)
	content.add_child(kc)

	_tape = []
	for ch in shifted_letters(_plain, shift):
		_tape.append({"sym": ch, "orig": ch})
	_head = 0
	_build_tape_view()
	_refresh_tape()

	# teclado de letras
	var grid := GridContainer.new()
	grid.columns = 13
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	var gc := CenterContainer.new()
	gc.add_child(grid)
	content.add_child(gc)
	for ch in LETTERS:
		grid.add_child(UI.button(ch, _write_letter.bind(ch), Vector2(58, 38), 19))

	var nav := UI.hbox(10)
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(nav)
	nav.add_child(UI.button("<  Mover à esquerda", _move_head.bind(-1), Vector2(230, 44), 18))
	nav.add_child(UI.button("Mover à direita  >", _move_head.bind(1), Vector2(230, 44), 18))
	nav.add_child(UI.button("Conferir mensagem", _check_message, Vector2(230, 44), 18))


func shifted_letters(plain: String, shift: int) -> PackedStringArray:
	var out: PackedStringArray = []
	for ch in plain:
		out.append(LETTERS[(LETTERS.find(ch) + shift) % 26])
	return out


func _key_row(title: String, shift: int, cipher_row: bool) -> Control:
	var row := UI.hbox(0)
	var t := UI.label(title, 15, UI.ACCENT)
	t.custom_minimum_size = Vector2(84, 0)
	row.add_child(t)
	for i in range(26):
		var ch: String = LETTERS[i] if cipher_row else LETTERS[(i - shift + 26) % 26]
		var l := UI.label(ch, 17, UI.TEXT if cipher_row else UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(34, 0)
		row.add_child(l)
	return row


func _move_head(d: int) -> void:
	if not _decode_active:
		return
	_head = clampi(_head + d, 0, _tape.size() - 1)
	_refresh_tape()


func _write_letter(ch: String) -> void:
	if not _decode_active:
		return
	_tape[_head]["sym"] = ch
	feedback.text = ""
	if _head < _tape.size() - 1:
		_head += 1
	_refresh_tape()


func _check_message() -> void:
	if not _decode_active:
		return
	for i in range(_plain.length()):
		if str(_tape[i]["sym"]) != _plain[i]:
			if str(_tape[i]["sym"]) == str(_tape[i]["orig"]):
				bad("A célula %d ainda está cifrada. Consulte a chave e escreva a letra original." % (i + 1))
			else:
				bad("A célula %d está errada. Procure a letra cifrada '%s' na linha de cima da chave e leia a letra de baixo." % [i + 1, _tape[i]["orig"]])
			_head = i
			_refresh_tape()
			return
	_decode_active = false
	step_done("Mensagem decifrada: %s" % _plain)


func _unhandled_key_input(event: InputEvent) -> void:
	if not _decode_active or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_LEFT:
		_move_head(-1)
	elif event.keycode == KEY_RIGHT:
		_move_head(1)
	elif event.keycode >= KEY_A and event.keycode <= KEY_Z:
		_write_letter(String.chr(event.keycode))
