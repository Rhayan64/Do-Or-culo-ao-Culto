extends "res://scripts/level_base.gd"
## Fase 1 - O Oráculo: Leibniz, o sistema binário e o I Ching.
## Etapa 1: como ler um trigrama como número binário.
## Etapa 2: a porta da caverna. Uma senha aleatória de 4 trigramas aparece em
## binário; o jogador precisa apertar os trigramas correspondentes. Errou:
## a senha é sorteada de novo. Acertou: a porta se abre.
## Convenção: linha inteira = 1, linha partida = 0, lendo de CIMA para BAIXO.

const TRIGRAMAS: Array = [
	{"bin": "111", "nome": "Céu"},
	{"bin": "000", "nome": "Terra"},
	{"bin": "100", "nome": "Montanha"},
	{"bin": "010", "nome": "Água"},
	{"bin": "110", "nome": "Vento"},
	{"bin": "001", "nome": "Trovão"},
	{"bin": "101", "nome": "Fogo"},
	{"bin": "011", "nome": "Lago"},
]
const TAM_SENHA: int = 4

var senha_correta: Array = []
var tentativa_jogador: Array = []
var porta: Control
var label_dica: Label
var label_tentativa: Label
var grid: GridContainer
var _ocupado: bool = false
var _venceu: bool = false


func _configure() -> void:
	level_index = 1
	backdrop = "cave"
	guide_id = "leibniz"
	level_title = "O Oráculo"
	level_subtitle = "Leibniz descobriu que tudo pode ser escrito com apenas dois símbolos."
	intro_lines = [
		{"bg": "guardians", "cast": [], "who": "", "text": "Em algum lugar fora do alcance dos relógios, existe uma organização encarregada de proteger a continuidade do tempo. Seus agentes observam os acontecimentos de todas as épocas e impedem que interferências alterem o curso da história.", "place": "Prólogo: a invasão temporal"},
		{"bg": "study", "cast": [], "who": "", "text": "Durante séculos, uma entidade conhecida como Demônio do Tempo permaneceu aprisionada em um intervalo temporal. Até que, no início do século XVII, um ritual rompeu parte de seu confinamento. (Tudo isto é ficção: Napier foi um matemático real, famoso pelos logaritmos, mas nunca invocou demônio algum.)", "place": "Laboratório de John Napier, século XVII"},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "napier", "text": "Finalmente... uma resposta. Passei anos procurando algo que estivesse além dos limites da natureza."},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "demonio", "text": "Você me libertou de uma parte da prisão, mortal. Em troca, posso mostrar aquilo que sua época jamais seria capaz de imaginar."},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "napier", "text": "O que você é?"},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "demonio", "text": "Sou aquele que permanece entre um segundo e outro. Fui condenado a uma eternidade dentro de um único instante. Agora, você ajudará a devolver ao mundo o sofrimento que me foi imposto."},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "napier", "text": "E o que deseja de mim?"},
		{"bg": "study", "cast": ["napier", "demonio"], "xs": [0.12, 0.88], "who": "demonio", "text": "Conhecimento. Você viajará por épocas que ainda não chegaram. Verá descobertas, máquinas e ideias. Traga-me aquilo que puder romper minha prisão."},
		{"bg": "study", "cast": [], "who": "", "text": "Napier aceita o acordo. Com uma pequena parcela do poder do demônio, começa a realizar saltos temporais e a visitar momentos importantes da história."},
		{"bg": "guardians", "cast": [], "who": "", "text": "Na Sala dos Guardiões do Tempo, os alarmes são acionados.", "place": "Sala dos Guardiões do Tempo"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Alerta de interferência temporal. Uma entidade não autorizada rompeu parcialmente sua prisão. Há alterações em acontecimentos históricos."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "guardiao", "text": "Conseguimos identificar o responsável?"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "John Napier. Ele está atravessando diferentes épocas e procurando conhecimentos que ainda não deveriam estar reunidos."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "guardiao", "text": "Se continuar, poderá comprometer a linha temporal inteira."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Precisamos enviar nosso melhor agente."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Espero que seja uma missão rápida. Ainda tinha planos para hoje."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Dotô, temos uma emergência. Um homem do século XVII está utilizando poderes temporais para interferir na história da computação."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Um homem do século XVII? E eu achando que meus problemas estavam todos no presente."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Este é o livro O Som do Trovão. Ele registra fenômenos temporais e contém os procedimentos necessários para conter entidades como a que foi invocada."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "E o amuleto?"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Permitirá que você atravesse os períodos afetados. Mas atenção: não estamos aqui para mudar a história. As descobertas precisam acontecer. Você deve impedir que Napier as corrompa ou as utilize para libertar o demônio."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Entendido. Encontrar o matemático, impedir o demônio e não bagunçar o passado. Simples."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Sua primeira pista aponta para o início do século XVIII. Um pensador está prestes a encontrar uma maneira de representar informações utilizando apenas dois símbolos."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Então vamos descobrir o que esse sujeito está procurando."},
		{"bg": "guardians", "cast": [], "who": "", "text": "Dotô ativa o amuleto e atravessa o primeiro portal."},
		{"bg": "study", "cast": [], "who": "", "text": "Hannover, 1701. O matemático e filósofo Gottfried Wilhelm Leibniz procura uma maneira de representar ideias e raciocínios por meio de um sistema simples. Ao mesmo tempo, recebe cartas de Joachim Bouvet, missionário jesuíta na China.", "place": "Hannover, 1701"},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "O Oráculo indicou esta época. Segundo os registros, Napier esteve aqui há pouco tempo.", "place": "Hannover, 1701"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A assinatura temporal é fraca, mas foi detectada perto de Leibniz. Não permita que Napier interfira na correspondência entre os dois pensadores.", "place": "A voz do Oráculo"},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Entendido. Vou observar de perto."},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.1, 0.9], "who": "leibniz", "text": "E se todo raciocínio pudesse virar um cálculo? Bastaria encontrar um alfabeto de ideias realmente simples..."},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Parece que cheguei na hora certa. Esse é o tipo de descoberta que Napier está procurando."},
		{"bg": "letters", "cast": [], "who": "", "text": "Do outro lado do mundo, o padre jesuíta francês Joachim Bouvet, missionário na China, responde às suas cartas.", "place": "Cartas entre a Europa e a China"},
		{"bg": "china_room", "cast": ["bouvet"], "xs": [0.3], "who": "bouvet", "text": "Leibniz, estudei o I Ching, o antigo livro do oráculo chinês. Ele é feito de figuras com linhas inteiras e linhas partidas.", "place": "Pequim, a missão jesuíta"},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "leibniz", "text": "Linhas inteiras e linhas partidas... duas formas distintas! É exatamente o meu sistema binário: tudo escrito só com 0 e 1.", "place": "Hannover"},
		{"bg": "study", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Dois símbolos capazes de representar informações. Se Napier conseguir se apropriar desse princípio, poderá usá-lo em seus experimentos."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A descoberta precisa ocorrer como na história. Acompanhe o raciocínio de Leibniz e certifique-se de que o registro do oráculo seja interpretado corretamente.", "place": "A voz do Oráculo"},
		{"bg": "china_room", "cast": ["bouvet"], "xs": [0.3], "who": "bouvet", "text": "Então o oráculo pode esconder um significado. Veja se consegue lê-lo.", "place": "Pequim"},
		{"bg": "cave", "cast": [], "who": "", "text": "Leibniz imagina uma caverna onde o oráculo guarda seus segredos, selada por uma pesada porta de pedra. A senha está escrita em binário.", "place": "A caverna do oráculo"},
		{"bg": "cave", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "Uma porta, uma senha e símbolos antigos. Pelo menos desta vez não preciso arrombar nada."},
		{"bg": "cave", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "leibniz", "text": "Só quem souber traduzir os símbolos do I Ching conseguirá abri-la."},
	]
	outro_lines = [
		{"bg": "cave_open", "cast": ["leibniz", "bouvet"], "xs": [0.16, 0.84], "who": "leibniz", "text": "A porta se abriu! O oráculo falava em binário o tempo todo.", "place": "A porta se abre"},
		{"bg": "cave_open", "cast": ["leibniz", "bouvet"], "xs": [0.16, 0.84], "who": "bouvet", "text": "Linhas inteiras e partidas, ligado e desligado, sim e não..."},
		{"bg": "cave_open", "cast": ["leibniz", "bouvet"], "xs": [0.16, 0.84], "who": "leibniz", "text": "Qualquer coisa serve, desde que tenha duas formas distintas. Com elas posso escrever números, letras, ideias."},
		{"bg": "cave_open", "cast": [], "who": "", "text": "Quase 250 anos depois, essa mesma ideia seria o alicerce de todos os computadores."},
		{"bg": "cave_open", "cast": ["leibniz", "protagonista"], "xs": [0.12, 0.9], "who": "protagonista", "text": "A primeira pista foi confirmada. A representação binária é uma das bases da computação. Mas onde está Napier?"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Detectei uma ruptura próxima. Ele esteve aqui e deixou um resíduo temporal, mas não conseguiu alterar a descoberta.", "place": "A voz do Oráculo"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Então está procurando algo mais. O que vem depois?"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A organização das instruções. A próxima interferência aponta para Londres, no século XIX."},
		{"bg": "cave_open", "cast": [], "who": "", "text": "Dotô ativa o amuleto. O portal se abre para uma oficina onde uma máquina experimental promete executar sequências de instruções."},
	]


func _register_steps() -> void:
	_steps.append(_step_legenda)
	_steps.append(_step_caverna)


# ------------------------------------------------------------ desenho dos trigramas

func _yao(on: bool, largura: float, altura: float) -> Control:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 0)
	linha.custom_minimum_size = Vector2(largura, altura)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var partes: int = 1 if on else 2
	for i in range(partes):
		if i == 1:
			var vao := Control.new()
			vao.custom_minimum_size = Vector2(largura * 0.2, 0)
			vao.mouse_filter = Control.MOUSE_FILTER_IGNORE
			linha.add_child(vao)
		var r := ColorRect.new()
		r.color = UI.PAPER
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha.add_child(r)
	return linha


## Trigrama: 3 linhas, da primeira (topo) para a última (base).
func _trigrama(bin: String, largura: float = 90.0, altura: float = 12.0) -> Control:
	var v := UI.vbox(7)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ch in bin:
		v.add_child(_yao(ch == "1", largura, altura))
	return v


func _nome_de(bin: String) -> String:
	for t in TRIGRAMAS:
		if t["bin"] == bin:
			return str(t["nome"])
	return "?"


# ------------------------------------------------------------ etapa 1: legenda

func _step_legenda() -> void:
	set_instruction("O I Ching tem 8 trigramas, figuras de 3 linhas. Leibniz percebeu que cada linha é um bit: linha INTEIRA = 1 e linha PARTIDA = 0. Lendo de cima para baixo, cada trigrama vira um número binário de 3 bits. Há 2 × 2 × 2 = 8 combinações possíveis, e todas aparecem no I Ching. Estude a tabela: você vai precisar dela na caverna.")
	content.add_child(UI.spacer())
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 18)
	var centro := CenterContainer.new()
	centro.add_child(g)
	content.add_child(centro)
	for t in TRIGRAMAS:
		var p := UI.panel(UI.PANEL_LIGHT, 8, 10)
		p.custom_minimum_size = Vector2(230, 0)
		var h := UI.hbox(16)
		p.add_child(h)
		h.add_child(_trigrama(str(t["bin"]), 70.0, 10.0))
		var col := UI.vbox(0)
		col.add_child(UI.label(str(t["nome"]), 20, UI.TEXT))
		col.add_child(UI.label(str(t["bin"]), 26, UI.ACCENT))
		h.add_child(col)
		g.add_child(p)
	content.add_child(UI.spacer())
	footer.add_child(UI.button("Entendi, abrir a caverna", _next_step, Vector2(320, 46), 20))


# ------------------------------------------------------------ etapa 2: caverna

func _step_caverna() -> void:
	set_instruction("A porta da caverna só abre com a senha do oráculo: 4 trigramas na ordem certa. A dica está escrita em binário. Traduza cada grupo de 3 bits (1 = linha inteira, 0 = partida, de cima para baixo) e aperte o trigrama correspondente. Se errar, o oráculo sorteia uma senha totalmente nova!")
	randomize()
	tentativa_jogador = []
	_ocupado = false
	_venceu = false

	var linha := UI.hbox(26)
	linha.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(linha)

	# ---- porta da caverna
	var area := Control.new()
	area.custom_minimum_size = Vector2(300, 330)
	linha.add_child(area)
	var luz := Panel.new()
	luz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	luz.add_theme_stylebox_override("panel", _arco(Color("ffd978")))
	area.add_child(luz)
	var luz_txt := UI.label("o segredo\ndo oráculo", 20, UI.INK, HORIZONTAL_ALIGNMENT_CENTER)
	luz_txt.set_anchors_preset(Control.PRESET_CENTER)
	luz_txt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	luz_txt.grow_vertical = Control.GROW_DIRECTION_BOTH
	area.add_child(luz_txt)
	porta = Panel.new()
	porta.name = "PortaCaverna"
	porta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	(porta as Panel).add_theme_stylebox_override("panel", _arco(Color("4a4f5c")))
	area.add_child(porta)
	var simbolo := _trigrama("101", 120.0, 14.0)
	simbolo.set_anchors_preset(Control.PRESET_CENTER)
	simbolo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	simbolo.grow_vertical = Control.GROW_DIRECTION_BOTH
	porta.add_child(simbolo)

	# ---- dica e botões
	var dir := UI.vbox(12)
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(dir)
	dir.add_child(UI.label("Senha do oráculo (em binário):", 18, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	label_dica = UI.label("", 44, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	dir.add_child(label_dica)
	label_tentativa = UI.label("", 20, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	dir.add_child(label_tentativa)

	grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var centro := CenterContainer.new()
	centro.add_child(grid)
	dir.add_child(centro)
	for t in TRIGRAMAS:
		var b := UI.button("", _verificar_entrada.bind(str(t["bin"])), Vector2(140, 112), 17)
		var v := UI.vbox(6)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lin := CenterContainer.new()
		lin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lin.add_child(_trigrama(str(t["bin"]), 80.0, 10.0))
		v.add_child(lin)
		var nome := UI.label(str(t["nome"]), 17, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(nome)
		b.add_child(v)
		grid.add_child(b)

	_gerar_nova_senha()


## Arco de pedra: cantos de cima bem arredondados.
func _arco(cor: Color) -> StyleBoxFlat:
	var sb := UI.box(cor, 8, Color("2b2f3a"), 4, 8)
	sb.corner_radius_top_left = 130
	sb.corner_radius_top_right = 130
	return sb


func _gerar_nova_senha() -> void:
	senha_correta.clear()
	# sorteia 4 símbolos aleatórios para formar a nova sequência
	for i in range(TAM_SENHA):
		senha_correta.append(str(TRIGRAMAS.pick_random()["bin"]))
	label_dica.text = " - ".join(senha_correta)
	_atualizar_tentativa()


func _atualizar_tentativa() -> void:
	var nomes: PackedStringArray = []
	for b in tentativa_jogador:
		nomes.append(_nome_de(str(b)))
	label_tentativa.text = "Sua tentativa (%d/%d):  %s" % [tentativa_jogador.size(), TAM_SENHA, " - ".join(nomes)]


func _verificar_entrada(valor_binario: String) -> void:
	if _ocupado or _venceu:
		return
	tentativa_jogador.append(valor_binario)
	var indice_atual: int = tentativa_jogador.size() - 1
	_atualizar_tentativa()

	if tentativa_jogador[indice_atual] != senha_correta[indice_atual]:
		_ocupado = true
		bad("Erro! %s não é %s. Uma nova senha está sendo gerada..." % [_nome_de(valor_binario), valor_binario])
		label_dica.modulate = Color(1, 0, 0)
		await wait(0.3)
		if not is_inside_tree():
			return
		label_dica.modulate = Color(1, 1, 1)
		# limpa o progresso do jogador e gera um puzzle totalmente novo
		tentativa_jogador.clear()
		_gerar_nova_senha()
		_ocupado = false
		return

	ok("Símbolo correto: %s (%s)" % [_nome_de(valor_binario), valor_binario])
	if tentativa_jogador.size() == senha_correta.size():
		_abrir_passagem()


func _abrir_passagem() -> void:
	_venceu = true
	for botao in grid.get_children():
		(botao as Button).disabled = true
	var tween := create_tween()
	tween.tween_property(porta, "modulate:a", 0.0, 1.0)
	await tween.finished
	if not is_inside_tree():
		return
	step_done("A senha de Leibniz foi decodificada e a porta da caverna se abriu! Cada linha inteira ou partida era um bit.")
