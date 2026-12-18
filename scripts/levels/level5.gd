extends "res://scripts/level_base.gd"
## Fase 5 - O Culto: Von Neumann, Dennis Ritchie, Ken Thompson e Linus Torvalds.
## Três minigames dentro da lavanderia secreta:
##   1) Ritchie: gerência de memória (malloc/free, fragmentação).
##   2) Thompson: pipeline, manter lavadora, secadora e passadora ocupadas.
##   3) Torvalds: escalonador de 2 CPUs com chegadas, prazos e troca de contexto.

# ---------------------------------------------------------------- memória
const HEAP_SIZE: int = 16
const MEM_EVENTS: Array = [
	{"op": "malloc", "name": "Brancas", "size": 4},
	{"op": "malloc", "name": "Coloridas", "size": 3},
	{"op": "malloc", "name": "Toalhas", "size": 3},
	{"op": "malloc", "name": "Lencois", "size": 2},
	{"op": "free", "name": "Coloridas"},
	{"op": "free", "name": "Lencois"},
	{"op": "malloc", "name": "Meias", "size": 2},
	{"op": "malloc", "name": "Edredons", "size": 5},
	{"op": "free", "name": "Brancas"},
	{"op": "malloc", "name": "Cobertores", "size": 5},
]
var _heap: Array = []
var _starts: Dictionary = {}
var _evi: int = 0
var _mem_hist: Array = []
var _mem_done: bool = false
var _mem_cells: Array = []
var _mem_instr: Label
var _mem_hint: Label
var _mem_code: Label

# ---------------------------------------------------------------- pipeline
const STAGE_NAMES: Array = ["Lavadora", "Secadora", "Passadora"]
const STAGE_TIME: float = 2.0
const TOTAL_LOADS: int = 5
const TIME_LIMIT: float = 24.0
var _queue: int = 0
var _stages: Array = []
var _finished: int = 0
var _elapsed: float = 0.0
var _pipe_running: bool = false
var _pipe_over: bool = false
var _bars: Array = []
var _stage_labels: Array = []
var _move_btns: Array = []
var _util_labels: Array = []
var _info_label: Label
var _start_btn: Button

# ---------------------------------------------------------------- escalonador
const SCH_SLOTS: int = 12
const SCH_COLORS: Array = [Color("6ab7ff"), Color("ff8fd1"), Color("8be28b"), Color("ffb86b"), Color("b49aff"), Color("7de0d0")]
const SCH_TASKS: Array = [
	{"id": "A", "name": "Uniformes do hospital", "prio": 1, "arr": 0, "dur": 3, "dl": 4},
	{"id": "B", "name": "Toalhas do hotel", "prio": 2, "arr": 0, "dur": 4, "dl": 8},
	{"id": "C", "name": "Edredons", "prio": 4, "arr": 0, "dur": 5, "dl": 12},
	{"id": "D", "name": "Camisas executivas", "prio": 3, "arr": 2, "dur": 2, "dl": 5},
	{"id": "E", "name": "Meias", "prio": 5, "arr": 3, "dur": 1, "dl": 12},
	{"id": "F", "name": "Vestido de noiva", "prio": 2, "arr": 4, "dur": 3, "dl": 8},
]
var _s_rem: Array = []
var _s_last: Array = [-1, -1]
var _s_assign: Array = [-1, -1]
var _s_time: int = 0
var _s_log: Array = [[], []]
var _s_hist: Array = []
var _sched_done: bool = false
var _sch_status: Label
var _sch_rows: VBoxContainer
var _sch_gantt: VBoxContainer


func _configure() -> void:
	level_index = 5
	backdrop = "laundry_front"
	guide_id = "ritchie"
	level_title = "O Culto"
	level_subtitle = "Memória, pipeline e escalonamento: a arquitetura de Von Neumann em ação."
	intro_lines = [
		{"bg": "laundry_front", "cast": [], "who": "", "text": "Uma lavanderia comum, numa tarde comum. Máquinas girando, cestos cheios, vapor no ar...", "place": "Uma lavanderia comum"},
		{"bg": "laundry_front", "cast": [], "who": "", "text": "Mas nos fundos, longe dos clientes, três figuras se reúnem em segredo: Dennis Ritchie, Ken Thompson e Linus Torvalds. Eles formam o Culto a Von Neumann."},
		{"bg": "laundry_front", "cast": ["protagonista"], "xs": [0.12], "who": "protagonista", "text": "Então este é o esconderijo? Depois de tudo, Napier escolheu uma lavanderia."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "A assinatura temporal está concentrada nos fundos. Os três indivíduos parecem estar organizando uma reunião em homenagem à arquitetura de Von Neumann.", "place": "A voz do Oráculo"},
		{"bg": "laundry_front", "cast": ["protagonista"], "xs": [0.12], "who": "protagonista", "text": "Pelo menos temos uma pista concreta. Vou entrar."},
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "ritchie", "text": "John von Neumann nos ensinou que programas e dados vivem na mesma memória, e que a máquina busca instruções, uma após a outra. Tudo o que construímos vem daí.", "place": "O altar secreto"},
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "thompson", "text": "Para a reunião secreta passar despercebida, a lavanderia precisa funcionar direitinho. Se desconfiarem, estamos perdidos."},
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "torvalds", "text": "Então vamos dividir o trabalho. Cada um cuida de uma parte, e cada parte é uma ideia central dos sistemas operacionais."},
		{"bg": "laundry_back", "cast": ["thompson", "protagonista", "torvalds"], "xs": [0.12, 0.3, 0.88], "who": "protagonista", "text": "Memória, processamento em etapas e organização de tarefas entre vários processadores... Isso explica por que Napier veio até aqui. Ele encontrou a arquitetura que faltava para seu mecanismo."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Precisamos descobrir o que ele pretende fazer com esse conhecimento. Não interrompa as atividades dos participantes. A reunião e a demonstração precisam seguir seu curso.", "place": "A voz do Oráculo"},
	]
	outro_lines = [
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "torvalds", "text": "A lavanderia funcionou como um bom sistema: memória organizada, pipeline cheio e tarefas na ordem certa.", "place": "A reunião secreta"},
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "thompson", "text": "Ninguém desconfiou de nada. A reunião pode começar."},
		{"bg": "laundry_back", "cast": ["ritchie", "thompson", "torvalds"], "xs": [0.14, 0.3, 0.88], "who": "ritchie", "text": "Ao grande Von Neumann: que a memória nunca falte e que nenhum ponteiro se perca!"},
		{"bg": "laundry_back", "cast": [], "who": "", "text": "Os três erguem uma meia limpa em homenagem ao ídolo. O Culto está a salvo."},
		{"bg": "laundry_back", "cast": ["ritchie", "protagonista"], "xs": [0.14, 0.9], "who": "protagonista", "text": "Um culto secreto em uma lavanderia... preciso admitir que não era o que eu esperava encontrar."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Dotô, detectei uma nova concentração de energia temporal. Está nos fundos da lavanderia.", "place": "A voz do Oráculo"},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Então Napier está aqui.", "place": "Os fundos da lavanderia"},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Finalmente. As peças estão reunidas. A representação binária, as instruções, a lógica, o processamento e a memória. Tudo aquilo de que preciso."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Napier! Acabou. Você não vai levar esse conhecimento."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Você ainda não compreendeu, guardião. Eu não quero apenas conhecer o futuro. Quero construir algo que me permita atravessar qualquer época sem depender dos limites impostos pelos Guardiões."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Você está sendo usado. O demônio não pretende dividir poder algum com você."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Ele me mostrou possibilidades que nenhum homem de minha época poderia imaginar. Não vou desistir agora."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "Ele está certo em uma coisa, guardião. O tempo não deve pertencer a vocês."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Então apareça e diga isso olhando para mim."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "Ainda não. Mas em breve não haverá mais prisão que me contenha."},
		{"bg": "laundry_back", "cast": [], "who": "", "text": "A energia temporal toma conta da lavanderia. As máquinas param, os ponteiros dos relógios giram ao contrário e as paredes começam a desaparecer."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "O que está acontecendo? Você disse que eu controlaria o mecanismo!"},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "Você cumpriu sua parte, matemático. Reuniu o conhecimento necessário. Agora não preciso mais de você."},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Não! Nosso acordo!"},
		{"bg": "laundry_back", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Eu avisei. Você abriu uma porta sem saber o que estava do outro lado."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "Dotô, a entidade está tentando se manifestar. Precisamos retornar à origem da ruptura. O ritual de Napier ainda está conectado à prisão temporal.", "place": "A voz do Oráculo"},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Então vamos fechar essa porta de uma vez."},
		{"bg": "laundry_back", "cast": [], "who": "", "text": "Dotô abre O Som do Trovão. Uma página até então oculta começa a brilhar. O amuleto aponta para o instante exato em que Napier realizou a invocação."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "O livro contém o procedimento de selamento. Mas você precisará alcançar o ponto de origem e impedir que a entidade atravesse completamente."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Entendido. Napier vai responder pelo que fez, e o demônio vai voltar para a prisão."},
		{"bg": "study", "cast": [], "who": "", "text": "Dotô retorna ao laboratório de Napier no instante em que o ritual começou. O espaço está deformado. Objetos aparecem em diferentes estados de conservação, e as sombras parecem se mover antes que seus donos se movam.", "place": "Confronto final: o instante da invocação"},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Você voltou. A entidade está tomando tudo. Eu não consigo mais controlar os saltos."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Você sabia que estava lidando com algo perigoso e mesmo assim continuou."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "Eu queria conhecer o futuro. Queria descobrir o que a humanidade ainda seria capaz de criar. Não imaginei que seria apenas uma ferramenta para ele."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Curiosidade não é o problema, Napier. O problema foi acreditar que poderia controlar uma força que não compreendia."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "Chega de conversa! Durante séculos fui obrigado a existir em um único instante. Agora todos os instantes serão meus!"},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "O Som do Trovão, chegou a hora de mostrar para que serve."},
		{"bg": "guardians", "cast": ["oraculo", "protagonista"], "xs": [0.1, 0.9], "who": "oraculo", "text": "O selo precisa ser ativado no ponto de origem. Use o amuleto para estabilizar o instante e o livro para concluir o aprisionamento.", "place": "A voz do Oráculo"},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "Você não pode me prender novamente! Eu sou aquilo que existe entre todos os momentos!", "place": "O laboratório de Napier"},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "E eu sou o agente encarregado de fechar a ocorrência."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "napier", "text": "O astrolábio ainda consegue estabilizar o ponto de origem. Posso ajudar, mas preciso de alguns instantes."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Faça isso. E não tente mais nenhum salto."},
		{"bg": "study", "cast": [], "who": "", "text": "Napier utiliza o que resta do astrolábio para estabilizar o ponto de origem. Dotô abre o livro e recita o procedimento de selamento."},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "demonio", "text": "NÃO! NÃO VOLTAREI PARA AQUELE INSTANTE!"},
		{"bg": "study", "cast": ["protagonista", "napier", "demonio"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Pelo poder dos Guardiões do Tempo, sua interferência termina aqui!"},
		{"bg": "study", "cast": [], "who": "", "text": "Uma onda de energia percorre o laboratório. A entidade é atraída para o interior de uma esfera luminosa. O espaço se contrai, os relógios voltam a funcionar e o portal se fecha."},
		{"bg": "study", "cast": ["protagonista", "napier"], "xs": [0.1, 0.9], "who": "napier", "text": "Acabou?"},
		{"bg": "study", "cast": ["protagonista", "napier"], "xs": [0.1, 0.9], "who": "protagonista", "text": "A entidade está presa novamente. Quanto a você, terá muito o que explicar aos Guardiões."},
		{"bg": "study", "cast": ["protagonista", "napier"], "xs": [0.1, 0.9], "who": "napier", "text": "Eu só queria conhecer o que ainda não havia sido descoberto."},
		{"bg": "study", "cast": ["protagonista", "napier"], "xs": [0.1, 0.9], "who": "protagonista", "text": "Então deveria ter começado respeitando o que já existia."},
		{"bg": "study", "cast": [], "who": "", "text": "O amuleto de Dotô emite um último brilho. A linha temporal está estabilizada."},
		{"bg": "guardians", "cast": [], "who": "", "text": "Dotô retorna à Sala dos Guardiões. Os alarmes cessam e os relógios voltam a marcar o mesmo fluxo temporal.", "place": "Epílogo: fim da jornada"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "guardiao", "text": "A linha temporal está estável. Todas as interferências foram encerradas."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "As descobertas históricas foram preservadas. O sistema binário, os algoritmos, a lógica, os modelos de computação e os fundamentos dos sistemas modernos continuam em seus devidos períodos."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "E Napier?"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Será mantido sob vigilância. Seus experimentos com a entidade foram interrompidos. A história continuará registrando suas contribuições matemáticas, mas os conhecimentos obtidos por meio dos saltos temporais não poderão ser utilizados."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "E o demônio?"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Novamente aprisionado. Desta vez, o selo foi reforçado."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Ótimo. Então missão cumprida."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "Você também preservou algo importante. As ideias que visitou demonstram como a computação foi construída ao longo de muitos séculos, a partir de contribuições diferentes."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "De dois símbolos a máquinas capazes de executar programas. É bastante coisa."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "oraculo", "text": "E tudo começou com pessoas curiosas o suficiente para fazer perguntas."},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Curiosidade é importante. Só não recomendo invocar demônios para acelerar a pesquisa."},
		{"bg": "guardians", "cast": [], "who": "", "text": "Dotô fecha O Som do Trovão. Uma nova inscrição aparece na última página: ‘O conhecimento transforma o mundo. A responsabilidade determina como o transformamos.’"},
		{"bg": "guardians", "cast": ["guardiao", "oraculo", "protagonista"], "xs": [0.1, 0.3, 0.9], "who": "protagonista", "text": "Gostei. Agora, se me dão licença, vou tirar umas férias. De preferência em uma época sem anomalias."},
		{"bg": "guardians", "cast": [], "who": "", "text": "A câmera se afasta da Sala dos Guardiões. A linha temporal permanece estável. Os acontecimentos da história da computação seguem seu curso."},
	]


func _register_steps() -> void:
	_steps.append(_step_pointers)
	_steps.append(_step_pipeline)
	_steps.append(_step_scheduler)


func _process(delta: float) -> void:
	if _pipe_running:
		_pipe_tick(delta)


# ================================================================ 1) MEMÓRIA (malloc / free)

func _step_pointers() -> void:
	_pipe_running = false
	set_guide("ritchie")
	say([
		{"bg": "laundry_front", "cast": ["ritchie"], "xs": [0.5], "who": "ritchie", "text": "Em C, malloc reserva um trecho CONTÍGUO da memória e devolve o endereço dele num ponteiro. free devolve o trecho ao sistema.", "place": "Memória"},
		{"bg": "laundry_front", "cast": ["ritchie"], "xs": [0.5], "who": "ritchie", "text": "O perigo é a fragmentação: sobram buracos pequenos e, mesmo com memória livre no total, um pedido grande falha. Planeje onde cada bloco vai ficar!"},
	], _setup_memory)


func _setup_memory() -> void:
	set_instruction("Dennis Ritchie cuida da memória (%d blocos). Siga as instruções na ordem. Em malloc, clique no bloco onde o trecho deve COMEÇAR (ele ocupa os blocos seguintes). Em free, clique no trecho que deve ser liberado. Se um malloc não couber, use Desfazer e reorganize." % HEAP_SIZE)
	_mem_reset_state()
	_mem_instr = UI.label("", 26, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_mem_instr)
	_mem_hint = UI.label("", 16, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_mem_hint)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(row)
	_mem_cells = []
	for i in range(HEAP_SIZE):
		var col := UI.vbox(2)
		row.add_child(col)
		var b := UI.button("", _on_mem_cell.bind(i), Vector2(66, 62), 18)
		col.add_child(b)
		_mem_cells.append(b)
		col.add_child(UI.label("0x%02X" % (i * 4), 12, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))

	_mem_code = UI.wrap_label("", 16, UI.GOOD)
	content.add_child(_mem_code)
	footer.add_child(UI.button("Desfazer", _mem_undo, Vector2(160, 46), 18))
	footer.add_child(UI.button("Reiniciar memória", _mem_restart, Vector2(220, 46), 18))
	_mem_render()


func _mem_reset_state() -> void:
	_heap = []
	for i in range(HEAP_SIZE):
		_heap.append("")
	_starts = {}
	_evi = 0
	_mem_hist = []
	_mem_done = false


func _mem_snapshot() -> void:
	_mem_hist.append({"heap": _heap.duplicate(), "starts": _starts.duplicate(), "evi": _evi})


func _mem_undo() -> void:
	if _mem_done or _mem_hist.is_empty():
		return
	var s: Dictionary = _mem_hist.pop_back()
	_heap = s["heap"]
	_starts = s["starts"]
	_evi = int(s["evi"])
	feedback.text = ""
	_mem_render()


func _mem_restart() -> void:
	if _mem_done:
		return
	_mem_reset_state()
	feedback.text = ""
	_mem_render()


func _largest_free_run() -> int:
	var best: int = 0
	var cur: int = 0
	for i in range(HEAP_SIZE):
		if str(_heap[i]) == "":
			cur += 1
			best = maxi(best, cur)
		else:
			cur = 0
	return best


func _free_total() -> int:
	var n: int = 0
	for x in _heap:
		if str(x) == "":
			n += 1
	return n


func _mem_color(name: String) -> Color:
	var pal: Array = [Color("6ab7ff"), Color("ff8fd1"), UI.GOOD, Color("ffb86b"), Color("b49aff"), Color("ff7a7a"), Color("7de0d0"), Color("e6d36a")]
	for k in range(MEM_EVENTS.size()):
		if str(MEM_EVENTS[k]["name"]) == name:
			return pal[k % pal.size()]
	return UI.DIM


func _mem_render() -> void:
	if _mem_instr == null or not is_instance_valid(_mem_instr):
		return
	for i in range(HEAP_SIZE):
		var b: Button = _mem_cells[i]
		var owner_name: String = str(_heap[i])
		if owner_name == "":
			b.text = ""
			b.add_theme_stylebox_override("normal", UI.box(Color("26304a"), 6, Color("55607f"), 2, 0))
			b.add_theme_stylebox_override("hover", UI.box(Color("34425f"), 6, UI.ACCENT, 2, 0))
			b.add_theme_stylebox_override("pressed", UI.box(Color("34425f"), 6, UI.ACCENT, 2, 0))
		else:
			b.text = owner_name.substr(0, 2)
			var c: Color = _mem_color(owner_name)
			b.add_theme_stylebox_override("normal", UI.box(c, 6, c.darkened(0.4), 2, 0))
			b.add_theme_stylebox_override("hover", UI.box(c.lightened(0.15), 6, UI.TEXT, 2, 0))
			b.add_theme_stylebox_override("pressed", UI.box(c.lightened(0.15), 6, UI.TEXT, 2, 0))
			b.add_theme_color_override("font_color", UI.INK)
			b.add_theme_color_override("font_hover_color", UI.INK)
	if _evi >= MEM_EVENTS.size():
		_mem_instr.text = "Todas as instruções executadas!"
		_mem_hint.text = ""
	else:
		var ev: Dictionary = MEM_EVENTS[_evi]
		if str(ev["op"]) == "malloc":
			_mem_instr.text = "%d/%d   p_%s = malloc(%d);" % [_evi + 1, MEM_EVENTS.size(), str(ev["name"]).to_lower(), int(ev["size"])]
			_mem_hint.text = "Clique no bloco inicial. Livres: %d blocos, maior trecho contíguo: %d." % [_free_total(), _largest_free_run()]
		else:
			_mem_instr.text = "%d/%d   free(p_%s);" % [_evi + 1, MEM_EVENTS.size(), str(ev["name"]).to_lower()]
			_mem_hint.text = "Clique em qualquer bloco de %s para liberá-lo." % ev["name"]
	var lines: PackedStringArray = []
	for k in _starts.keys():
		lines.append("char *p_%s = 0x%02X;" % [str(k).to_lower(), int(_starts[k]) * 4])
	_mem_code.text = "Ponteiros ativos:   " + ("   ".join(lines) if lines.size() > 0 else "(nenhum)")


func _on_mem_cell(i: int) -> void:
	if _mem_done or _evi >= MEM_EVENTS.size():
		return
	var ev: Dictionary = MEM_EVENTS[_evi]
	if str(ev["op"]) == "free":
		var who: String = str(_heap[i])
		if who != str(ev["name"]):
			bad("Esse não é o trecho de %s. Clique num bloco de %s para liberá-lo." % [ev["name"], ev["name"]])
			return
		_mem_snapshot()
		for k in range(HEAP_SIZE):
			if str(_heap[k]) == who:
				_heap[k] = ""
		_starts.erase(who)
		_evi += 1
		feedback.text = ""
	else:
		var n: int = int(ev["size"])
		if i + n > HEAP_SIZE:
			bad("Segmentation fault! Começando em 0x%02X o trecho de %d blocos passa do fim da memória." % [i * 4, n])
			return
		for k in range(i, i + n):
			if str(_heap[k]) != "":
				bad("Conflito! O bloco 0x%02X já pertence a %s. Um malloc precisa de %d blocos livres seguidos." % [k * 4, _heap[k], n])
				return
		_mem_snapshot()
		for k in range(i, i + n):
			_heap[k] = str(ev["name"])
		_starts[str(ev["name"])] = i
		_evi += 1
		feedback.text = ""
	_mem_after_event()


## Depois de cada evento: confere se terminou ou se o próximo malloc já não cabe.
func _mem_after_event() -> void:
	_mem_render()
	if _evi >= MEM_EVENTS.size():
		_mem_done = true
		UI.clear(footer)
		step_done("Memória organizada! Nenhum malloc falhou e nenhum ponteiro ficou perdido. Planejar a ordem dos blocos evita a fragmentação.")
		return
	var nxt: Dictionary = MEM_EVENTS[_evi]
	if str(nxt["op"]) == "malloc" and _largest_free_run() < int(nxt["size"]):
		bad("Out of memory! Há %d blocos livres, mas o maior trecho contíguo tem só %d e o próximo malloc pede %d. Isso é fragmentação. Use Desfazer e coloque os blocos de outro jeito." % [_free_total(), _largest_free_run(), int(nxt["size"])])


# ================================================================ 2) PIPELINE

func _step_pipeline() -> void:
	set_guide("thompson")
	say([
		{"bg": "laundry_front", "cast": ["thompson"], "xs": [0.5], "who": "thompson", "text": "Pipeline é como uma linha de montagem: enquanto a secadora trabalha numa carga, a lavadora já começa a próxima. Ninguém fica parado.", "place": "Pipeline"},
		{"bg": "laundry_front", "cast": ["thompson"], "xs": [0.5], "who": "thompson", "text": "Lavar, secar e passar levam 2 segundos cada. Se esperarmos uma carga terminar tudo antes de começar a outra, perdemos tempo demais. Mantenha todas ocupadas!"},
	], _setup_pipeline)


func _setup_pipeline() -> void:
	set_instruction("Ken Thompson cuida do pipeline. Clique em 'Iniciar turno' e mova as cargas assim que cada etapa terminar. Termine as %d cargas em até %d segundos, mantendo lavadora, secadora e passadora sempre ocupadas (sem usar o pipeline, levaria 30 s)." % [TOTAL_LOADS, int(TIME_LIMIT)])
	_reset_pipeline()
	_bars = []
	_stage_labels = []
	_move_btns = []
	_util_labels = []

	_info_label = UI.label("", 22, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_info_label)

	var row := UI.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(row)

	# fila de entrada
	var qcol := UI.vbox(8)
	qcol.custom_minimum_size = Vector2(170, 0)
	row.add_child(qcol)
	qcol.add_child(UI.label("Fila de cestos", 18, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var qlabel := UI.label("", 40, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	qlabel.name = "QueueLabel"
	qcol.add_child(qlabel)
	var b0 := UI.button("Carregar na lavadora", _move_load.bind(-1), Vector2(0, 50), 16)
	qcol.add_child(b0)
	_move_btns.append(b0)

	for i in range(3):
		var pc := UI.panel(UI.PANEL_LIGHT, 10, 10)
		pc.custom_minimum_size = Vector2(210, 0)
		row.add_child(pc)
		var v := UI.vbox(8)
		pc.add_child(v)
		v.add_child(UI.label(STAGE_NAMES[i], 22, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 22)
		bar.max_value = STAGE_TIME
		bar.show_percentage = false
		v.add_child(bar)
		_bars.append(bar)
		var st := UI.label("", 16, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(st)
		_stage_labels.append(st)
		var ul := UI.label("", 14, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(ul)
		_util_labels.append(ul)
		var nxt: String = "Mandar para a %s" % STAGE_NAMES[i + 1].to_lower() if i < 2 else "Retirar (pronto!)"
		var mb := UI.button(nxt, _move_load.bind(i), Vector2(0, 50), 16)
		v.add_child(mb)
		_move_btns.append(mb)

	_start_btn = UI.button("Iniciar turno", _start_pipeline, Vector2(260, 46), 20)
	footer.add_child(_start_btn)
	_pipe_ui_update()


func _reset_pipeline() -> void:
	_queue = TOTAL_LOADS
	_stages = []
	for i in range(3):
		_stages.append({"load": -1, "progress": 0.0, "done": false, "busy": 0.0})
	_finished = 0
	_elapsed = 0.0
	_pipe_running = false
	_pipe_over = false


func _start_pipeline() -> void:
	_reset_pipeline()
	_pipe_running = true
	feedback.text = ""
	_start_btn.disabled = true
	_start_btn.text = "Turno em andamento..."
	_pipe_ui_update()


func _can_move(i: int) -> bool:
	if not _pipe_running:
		return false
	if i == -1:
		return _queue > 0 and int(_stages[0]["load"]) == -1
	if i < 2:
		return bool(_stages[i]["done"]) and int(_stages[i + 1]["load"]) == -1
	return bool(_stages[2]["done"])


func _move_load(i: int) -> void:
	if not _can_move(i):
		return
	if i == -1:
		_queue -= 1
		_stages[0] = {"load": TOTAL_LOADS - _queue, "progress": 0.0, "done": false, "busy": _stages[0]["busy"]}
	elif i < 2:
		var ld: int = int(_stages[i]["load"])
		_stages[i]["load"] = -1
		_stages[i]["done"] = false
		_stages[i]["progress"] = 0.0
		_stages[i + 1] = {"load": ld, "progress": 0.0, "done": false, "busy": _stages[i + 1]["busy"]}
	else:
		_stages[2]["load"] = -1
		_stages[2]["done"] = false
		_stages[2]["progress"] = 0.0
		_finished += 1
		if _finished >= TOTAL_LOADS:
			_end_pipeline()
	_pipe_ui_update()


func _pipe_tick(delta: float) -> void:
	_elapsed += delta
	for s in _stages:
		if int(s["load"]) >= 0 and not bool(s["done"]):
			s["progress"] = float(s["progress"]) + delta
			s["busy"] = float(s["busy"]) + delta
			if float(s["progress"]) >= STAGE_TIME:
				s["progress"] = STAGE_TIME
				s["done"] = true
	_pipe_ui_update()


func _end_pipeline() -> void:
	_pipe_running = false
	_pipe_over = true
	var util_sum: float = 0.0
	for s in _stages:
		util_sum += float(s["busy"]) / maxf(_elapsed, 0.01)
	var util: int = int(round(util_sum / 3.0 * 100.0))
	if _elapsed <= TIME_LIMIT:
		UI.clear(footer)
		step_done("Turno encerrado em %.1f s (meta: %d s). Ocupação média das máquinas: %d%%. Sem pipeline seriam 30 s!" % [_elapsed, int(TIME_LIMIT), util])
	else:
		bad("Terminou em %.1f s, acima da meta de %d s (ocupação média %d%%). Tente manter as três máquinas ocupadas ao mesmo tempo." % [_elapsed, int(TIME_LIMIT), util])
		_start_btn.disabled = false
		_start_btn.text = "Tentar de novo"


func _pipe_ui_update() -> void:
	if _info_label == null or not is_instance_valid(_info_label):
		return
	_info_label.text = "Tempo: %.1f s / meta %d s        Cargas prontas: %d/%d" % [_elapsed, int(TIME_LIMIT), _finished, TOTAL_LOADS]
	var q: Label = content.find_child("QueueLabel", true, false) as Label
	if q:
		q.text = str(_queue)
	for i in range(3):
		var s: Dictionary = _stages[i]
		(_bars[i] as ProgressBar).value = float(s["progress"])
		var txt: String = "vazia (ociosa)"
		if int(s["load"]) >= 0:
			txt = "carga %d: pronta, aguardando" % int(s["load"]) if bool(s["done"]) else "carga %d em andamento" % int(s["load"])
		(_stage_labels[i] as Label).text = txt
		var occ: float = float(s["busy"]) / maxf(_elapsed, 0.01) * 100.0 if _elapsed > 0.0 else 0.0
		(_util_labels[i] as Label).text = "ocupação: %d%%" % int(occ)
	for k in range(_move_btns.size()):
		(_move_btns[k] as Button).disabled = not _can_move(k - 1)


# ================================================================ 3) ESCALONADOR (2 CPUs)

func _step_scheduler() -> void:
	_pipe_running = false
	set_guide("torvalds")
	say([
		{"bg": "laundry_front", "cast": ["torvalds"], "xs": [0.5], "who": "torvalds", "text": "O escalonador decide, a cada instante, qual tarefa roda em qual processador. Pedidos novos chegam o tempo todo e cada um tem prazo.", "place": "Escalonamento"},
		{"bg": "laundry_front", "cast": ["torvalds"], "xs": [0.5], "who": "torvalds", "text": "Temos duas CPUs. Trocar uma CPU de tarefa no meio do serviço custa uma troca de contexto: aquela unidade de tempo é perdida. Planeje com cuidado!"},
	], _setup_scheduler)


func _setup_scheduler() -> void:
	set_instruction("Linus Torvalds cuida do escalonamento. A cada unidade de tempo, escolha qual tarefa roda na CPU 1 e na CPU 2 (só tarefas que já chegaram) e clique em 'Avançar'. Trocar uma CPU para outra tarefa deixando a anterior inacabada gasta o tempo em troca de contexto. Todas devem terminar até o prazo.")
	_sch_reset_state()
	_sch_status = UI.label("", 20, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_sch_status)
	_sch_rows = UI.vbox(1)
	content.add_child(_sch_rows)
	_sch_gantt = UI.vbox(2)
	content.add_child(_sch_gantt)
	footer.add_child(UI.button("Voltar 1 unidade", _sch_undo, Vector2(210, 46), 18))
	footer.add_child(UI.button("Recomeçar", _sch_restart, Vector2(160, 46), 18))
	footer.add_child(UI.button("Avançar 1 unidade", _sch_advance, Vector2(250, 46), 20))
	_sch_render()


func _sch_reset_state() -> void:
	_s_rem = []
	for t in SCH_TASKS:
		_s_rem.append(int(t["dur"]))
	_s_last = [-1, -1]
	_s_assign = [-1, -1]
	_s_time = 0
	_s_log = [[], []]
	_s_hist = []
	_sched_done = false


func _sch_restart() -> void:
	if _sched_done:
		return
	_sch_reset_state()
	feedback.text = ""
	_sch_render()


func _sch_undo() -> void:
	if _sched_done or _s_hist.is_empty():
		return
	var s: Dictionary = _s_hist.pop_back()
	_s_rem = s["rem"]
	_s_last = s["last"]
	_s_time = int(s["time"])
	_s_log = s["log"]
	_s_assign = [-1, -1]
	feedback.text = ""
	_sch_render()


func _sch_ready(i: int) -> bool:
	return int(SCH_TASKS[i]["arr"]) <= _s_time and int(_s_rem[i]) > 0


func _sch_pick(i: int, cpu: int) -> void:
	if _sched_done or not _sch_ready(i):
		return
	if int(_s_assign[cpu]) == i:
		_s_assign[cpu] = -1
	else:
		_s_assign[cpu] = i
		var other: int = 1 - cpu
		if int(_s_assign[other]) == i:
			_s_assign[other] = -1
	feedback.text = ""
	_sch_render()


func _sch_advance() -> void:
	if _sched_done:
		return
	_s_hist.append({"rem": _s_rem.duplicate(), "last": _s_last.duplicate(), "time": _s_time, "log": [(_s_log[0] as Array).duplicate(), (_s_log[1] as Array).duplicate()]})
	var wasted: PackedStringArray = []
	for c in range(2):
		var a: int = int(_s_assign[c])
		var lst: int = int(_s_last[c])
		if a < 0:
			_s_last[c] = -1
			(_s_log[c] as Array).append("")
			continue
		if lst >= 0 and lst != a and int(_s_rem[lst]) > 0:
			_s_last[c] = a
			(_s_log[c] as Array).append("~")
			wasted.append("CPU %d perdeu a unidade trocando de %s para %s" % [c + 1, SCH_TASKS[lst]["id"], SCH_TASKS[a]["id"]])
			continue
		_s_rem[a] = int(_s_rem[a]) - 1
		_s_last[c] = a
		(_s_log[c] as Array).append(str(SCH_TASKS[a]["id"]))
	_s_time += 1
	_s_assign = [-1, -1]
	var late: PackedStringArray = []
	var all_done: bool = true
	for i in range(SCH_TASKS.size()):
		if int(_s_rem[i]) > 0:
			all_done = false
			if _s_time >= int(SCH_TASKS[i]["dl"]):
				late.append("%s (prazo %d)" % [SCH_TASKS[i]["name"], int(SCH_TASKS[i]["dl"])])
	_sch_render()
	if not late.is_empty():
		bad("Prazo estourado em t=%d: %s. Use 'Voltar 1 unidade' ou 'Recomeçar' e reveja a ordem. Dica: quem chega depois pode ter prazo mais curto que quem já está rodando." % [_s_time, ", ".join(late)])
		return
	if all_done:
		_sched_done = true
		UI.clear(footer)
		step_done("Todas as tarefas dentro do prazo, em %d unidades de tempo! Equilibrar prioridade, prazo e custo de troca de contexto é o trabalho do escalonador." % _s_time)
		return
	if not wasted.is_empty():
		feedback.add_theme_color_override("font_color", UI.ACCENT)
		feedback.text = "Troca de contexto: " + "; ".join(wasted) + "."
	else:
		feedback.text = ""


func _sch_render() -> void:
	if _sch_rows == null or not is_instance_valid(_sch_rows):
		return
	var done_n: int = 0
	for r in _s_rem:
		if int(r) == 0:
			done_n += 1
	_sch_status.text = "Tempo t = %d        Concluídas: %d/%d" % [_s_time, done_n, SCH_TASKS.size()]
	UI.clear(_sch_rows)
	for i in range(SCH_TASKS.size()):
		var tk: Dictionary = SCH_TASKS[i]
		var row := UI.hbox(8)
		var badge := UI.panel(SCH_COLORS[i % SCH_COLORS.size()], 6, 0)
		badge.custom_minimum_size = Vector2(34, 0)
		badge.add_child(UI.label(str(tk["id"]), 15, UI.INK, HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(badge)
		var nm := UI.label(str(tk["name"]), 16, UI.TEXT)
		nm.custom_minimum_size = Vector2(230, 0)
		row.add_child(nm)
		var info := UI.label("prio %d    chega: %d    duração: %d    prazo: %d" % [int(tk["prio"]), int(tk["arr"]), int(tk["dur"]), int(tk["dl"])], 15, UI.DIM)
		info.custom_minimum_size = Vector2(470, 0)
		row.add_child(info)
		var st: String
		var stc: Color = UI.DIM
		if int(_s_rem[i]) == 0:
			st = "concluída"
			stc = UI.GOOD
		elif int(tk["arr"]) > _s_time:
			st = "ainda não chegou"
		else:
			st = "falta %d" % int(_s_rem[i])
			stc = UI.TEXT
		var sl := UI.label(st, 15, stc)
		sl.custom_minimum_size = Vector2(130, 0)
		row.add_child(sl)
		for c in range(2):
			var bt := UI.button("CPU %d" % (c + 1), _sch_pick.bind(i, c), Vector2(70, 26), 13)
			bt.disabled = not _sch_ready(i)
			UI.style_toggle(bt, int(_s_assign[c]) == i)
			row.add_child(bt)
		_sch_rows.add_child(row)
	UI.clear(_sch_gantt)
	_sch_gantt.add_child(UI.label("Linha do tempo   (~ = troca de contexto)", 14, UI.DIM))
	for c in range(2):
		var line := UI.hbox(2)
		var cl := UI.label("CPU %d" % (c + 1), 15, UI.TEXT)
		cl.custom_minimum_size = Vector2(60, 0)
		line.add_child(cl)
		for k in range(SCH_SLOTS):
			var lg: Array = _s_log[c]
			var txt: String = ""
			var col: Color = Color("26304a")
			if k < lg.size():
				txt = str(lg[k])
				if txt == "~":
					col = UI.BAD
				elif txt != "":
					for q in range(SCH_TASKS.size()):
						if str(SCH_TASKS[q]["id"]) == txt:
							col = SCH_COLORS[q % SCH_COLORS.size()]
			var cell := UI.panel(col, 4, 0)
			cell.custom_minimum_size = Vector2(40, 24)
			cell.add_child(UI.label(txt, 14, UI.INK, HORIZONTAL_ALIGNMENT_CENTER))
			line.add_child(cell)
		_sch_gantt.add_child(line)
