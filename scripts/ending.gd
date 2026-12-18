extends Control
## Tela final: resumo da viagem pela história da computação.

const UI = preload("res://scripts/ui/ui.gd")
const SceneArt = preload("res://scripts/ui/scene_art.gd")
const Portrait = preload("res://scripts/ui/portrait.gd")

const RECAP: Array = [
	["1. O Oráculo", "Leibniz viu no I Ching o sistema binário: tudo que tem duas formas distintas pode virar informação."],
	["2. Poesia em cartões", "Ada Lovelace percebeu que a ordem das instruções é um algoritmo, e que máquinas poderiam ir além dos números."],
	["3. Verdadeiro ou falso", "Boole, Shannon e Hopper: a lógica vira circuito e o circuito vira computador."],
	["4. A Guerra", "Turing mostrou que uma fita, um cabeçote e uma tabela de regras bastam para computar qualquer coisa."],
	["5. O Culto", "Von Neumann: programa e dados na mesma memória. Memória (malloc e free), pipeline e escalonamento de várias CPUs sustentam o que veio depois."],
]
const CAST: Array = ["protagonista", "leibniz", "bouvet", "ada", "babbage", "boole", "hopper", "turing", "vonneumann", "ritchie", "thompson", "torvalds"]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	add_child(SceneArt.new("binary_rain"))
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.08, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# todos os personagens enfileirados no rodapé (retratos sobrepostos)
	var n: int = CAST.size()
	var step: float = (1280.0 - 2.0 * 30.0 - 200.0) / float(n - 1)
	for i in range(n):
		var p = Portrait.new()
		add_child(p)
		p.setup(str(CAST[i]), false, Vector2(1280.0, 720.0), 300.0)
		p.home = Vector2(30.0 + step * i, 720.0 - 300.0 + 30.0)
		p.show_now()

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 24)
	add_child(margin)
	var v := UI.vbox(10)
	margin.add_child(v)

	v.add_child(UI.label("Fim da jornada", 44, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.wrap_label("Dotô selou o demônio e a linha do tempo está a salvo. Dos hexagramas do I Ching às lavanderias secretas do culto a Von Neumann: tudo o que você usa hoje começou como uma ideia simples.", 19, UI.TEXT))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for r in RECAP:
		var p := UI.panel(Color(UI.PANEL.r, UI.PANEL.g, UI.PANEL.b, 0.92), 10, 10)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pv := UI.vbox(2)
		p.add_child(pv)
		pv.add_child(UI.label(str(r[0]), 19, UI.ACCENT))
		pv.add_child(UI.wrap_label(str(r[1]), 15, UI.TEXT))
		g.add_child(p)
	var row := UI.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	row.add_child(UI.button("Voltar ao menu", Game.go_menu, Vector2(220, 48), 20))
	row.add_child(UI.button("Jogar de novo", Game.go_to_level.bind(1), Vector2(220, 48), 20))
