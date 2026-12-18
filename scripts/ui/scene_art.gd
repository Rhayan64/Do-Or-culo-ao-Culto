extends Control
## Cenários desenhados por código (1280x720), com animações leves.
## Chaves: letters, china_room, study, cave, cave_open, binary_rain, workshop,
## loom, ada_dream, boole_study, relays, mark2, bug_log, bletchley_night,
## bletchley_dawn, hut, laundry_front, laundry_back.

const Data = preload("res://scripts/ui/characters.gd")

var scene: String = ""
var t: float = 0.0
var _portrait: Control


func _init(p_scene: String = "") -> void:
	scene = p_scene
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t = randf() * 10.0
	if scene == "laundry_back":
		var tr := TextureRect.new()
		tr.texture = Data.face("vonneumann")
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_portrait = tr
		add_child(_portrait)
		resized.connect(_place_portrait)
		_place_portrait()


func _place_portrait() -> void:
	if _portrait == null:
		return
	var s: float = size.x / 1280.0
	_portrait.position = Vector2(584.0, 148.0) * s
	_portrait.size = Vector2(112.0, 112.0) * s


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


# ------------------------------------------------------------ helpers

func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x, y, w, h), c)


func _c(x: float, y: float, r: float, c: Color) -> void:
	draw_circle(Vector2(x, y), r, c)


func _l(x1: float, y1: float, x2: float, y2: float, c: Color, w: float = 2.0) -> void:
	draw_line(Vector2(x1, y1), Vector2(x2, y2), c, w)


func _pp(flat: Array, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	draw_colored_polygon(pts, c)


func _ell(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a: float = TAU * i / 24.0
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	draw_colored_polygon(pts, c)


func _grad(x0: float, y0: float, x1: float, y1: float, top: Color, bot: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]), PackedColorArray([top, top, bot, bot]))


func _txt(x: float, y: float, text: String, sz: int, c: Color, w: float = -1.0, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), text, align as HorizontalAlignment, w, sz, c)


func _hash(n: int) -> float:
	return float(absi(hash(n)) % 1000) / 1000.0


func _flame(x: float, y: float, k: float) -> void:
	var fl: float = sin(t * 11.0 + x) * 2.5
	_c(x, y - 6.0, 46.0 * k + fl, Color(1.0, 0.8, 0.4, 0.10))
	_c(x, y - 6.0, 26.0 * k + fl, Color(1.0, 0.8, 0.4, 0.14))
	_pp([x - 6.0 * k, y, x + 6.0 * k, y, x + fl * 0.6, y - 24.0 * k - fl], Color("ffb22e"))
	_pp([x - 3.0 * k, y, x + 3.0 * k, y, x + fl * 0.4, y - 13.0 * k], Color("fff3b0"))


func _gear(cx: float, cy: float, r: float, teeth: int, ang: float, c: Color) -> void:
	var pts := PackedVector2Array()
	var n: int = teeth * 4
	for i in range(n):
		var a: float = ang + TAU * float(i) / float(n)
		var rr: float = r if (i % 4 == 1 or i % 4 == 2) else r * 0.82
		pts.append(Vector2(cx + cos(a) * rr, cy + sin(a) * rr))
	draw_colored_polygon(pts, c)
	draw_circle(Vector2(cx, cy), r * 0.32, c.darkened(0.45))
	for k in range(4):
		var a2: float = ang + k * PI * 0.5
		draw_line(Vector2(cx, cy), Vector2(cx + cos(a2) * r * 0.7, cy + sin(a2) * r * 0.7), c.darkened(0.3), 3.0)


func _stars(n: int, maxy: float) -> void:
	for i in range(n):
		var x: float = fposmod(float(i) * 173.0 + 41.0, 1280.0)
		var y: float = fposmod(float(i) * 97.0 + 13.0, maxy)
		var a: float = 0.35 + 0.35 * sin(t * 2.0 + float(i))
		_c(x, y, 1.5 + float(i % 3) * 0.5, Color(1, 1, 1, a))


func _bricks(y0: float, y1: float, col: Color, dark: Color) -> void:
	_r(0, y0, 1280, y1 - y0, col)
	var row: int = 0
	var y: float = y0
	while y < y1:
		_l(0, y, 1280, y, dark, 2.0)
		var off: float = 40.0 if row % 2 == 0 else 0.0
		var x: float = off
		while x < 1280.0:
			_l(x, y, x, minf(y + 36.0, y1), dark, 2.0)
			x += 80.0
		y += 36.0
		row += 1


# ------------------------------------------------------------ desenho

func _draw() -> void:
	var s: float = size.x / 1280.0
	if s <= 0.0:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	match scene:
		"letters": _s_letters()
		"china_room": _s_china_room()
		"study": _s_study()
		"cave": _s_cave(false)
		"cave_open": _s_cave(true)
		"binary_rain": _s_rain()
		"workshop": _s_workshop()
		"loom": _s_loom()
		"ada_dream": _s_ada_dream()
		"boole_study": _s_boole()
		"relays": _s_relays()
		"mark2": _s_mark2()
		"bug_log": _s_bug_log()
		"bletchley_night": _s_bletchley(false)
		"bletchley_dawn": _s_bletchley(true)
		"hut": _s_hut()
		"guardians": _s_guardians()
		"laundry_front": _s_laundry_front()
		"laundry_back": _s_laundry_back()
		_:
			_grad(0, 0, 1280, 720, Color("1a2236"), Color("0f1420"))


# ---- 1. cartas viajando de Pequim a Hannover
func _s_letters() -> void:
	_grad(0, 0, 1280, 720, Color("1c2a52"), Color("e08a4f"))
	_stars(40, 300.0)
	_c(640, 470, 96, Color("ffd28a"))
	_pp([0, 720, 0, 560, 200, 530, 420, 570, 640, 540, 860, 575, 1080, 535, 1280, 565, 1280, 720], Color("2a2540"))
	# Hannover
	for i in range(5):
		var hx: float = 70.0 + i * 62.0
		var hh: float = 60.0 + float((i * 37) % 40)
		_r(hx, 560.0 - hh, 52, hh, Color("3a2f4f"))
		_pp([hx - 4.0, 560.0 - hh, hx + 56.0, 560.0 - hh, hx + 26.0, 560.0 - hh - 30.0], Color("6b3a3a"))
		_r(hx + 16.0, 560.0 - hh + 14.0, 10, 14, Color("ffd978"))
	_r(372, 430, 26, 130, Color("3a2f4f"))
	_pp([368, 430, 402, 430, 385, 380], Color("4a7a6a"))
	# China: pagode
	for i in range(4):
		var w: float = 160.0 - i * 28.0
		var y: float = 560.0 - (i + 1) * 62.0
		_r(1000.0 + (160.0 - w) * 0.5 + 12.0, y + 30.0, w - 24.0, 32, Color("7a2a2a"))
		_pp([1000.0 + (160.0 - w) * 0.5 - 14.0, y + 34.0, 1000.0 + (160.0 + w) * 0.5 + 14.0, y + 34.0, 1000.0 + (160.0 + w) * 0.5 - 6.0, y + 20.0, 1000.0 + (160.0 - w) * 0.5 + 6.0, y + 20.0], Color("2a1a1a"))
	_pp([1075, 280, 1085, 280, 1080, 250], Color("e8c04a"))
	# rota pontilhada e envelope
	var a := Vector2(1080, 440)
	var b := Vector2(230, 440)
	var ctrl := Vector2(655, 40)
	for k in range(26):
		var u: float = float(k) / 25.0
		var p: Vector2 = a.lerp(ctrl, u).lerp(ctrl.lerp(b, u), u)
		_c(p.x, p.y, 3.0, Color(1, 1, 1, 0.5))
	var u2: float = fposmod(t * 0.2, 1.0)
	var pe: Vector2 = a.lerp(ctrl, u2).lerp(ctrl.lerp(b, u2), u2)
	_r(pe.x - 24.0, pe.y - 16.0, 48, 32, Color("f6efe0"))
	_pp([pe.x - 24.0, pe.y - 16.0, pe.x + 24.0, pe.y - 16.0, pe.x, pe.y + 4.0], Color("d9cdb0"))
	_c(pe.x, pe.y + 2.0, 5.0, Color("b33a3a"))
	_txt(70, 360, "Hannover", 28, Color(1, 1, 1, 0.85))
	_txt(1010, 215, "Pequim", 28, Color(1, 1, 1, 0.85))


# ---- 2. sala na China com o rolo do I Ching
func _s_china_room() -> void:
	_grad(0, 0, 1280, 620, Color("5a1f1f"), Color("2b0f10"))
	_r(0, 610, 1280, 110, Color("2a1a12"))
	for i in range(8):
		_l(0, 610.0 + i * 15.0, 1280, 610.0 + i * 15.0, Color("1c110b"), 2.0)
	# janela com pagode
	_r(120, 80, 330, 310, Color("2b1209"))
	_grad(135, 95, 435, 375, Color("0d1630"), Color("3a3a6a"))
	_c(360, 190, 34, Color("fff1c4"))
	_stars(6, 150.0)
	_pp([200, 375, 200, 300, 215, 300, 215, 280, 230, 280, 230, 260, 245, 260, 245, 280, 260, 280, 260, 300, 275, 300, 275, 375], Color("151225"))
	_l(285, 95, 285, 375, Color("2b1209"), 6.0)
	_l(135, 235, 435, 235, Color("2b1209"), 6.0)
	# lanternas
	for x in [560.0, 700.0, 840.0]:
		var sw: float = sin(t * 1.4 + x) * 6.0
		_l(x, 0, x + sw, 90, Color("e8c04a"), 2.0)
		_c(x + sw, 130, 62, Color(1.0, 0.5, 0.2, 0.08))
		_ell(x + sw, 130, 32, 40, Color("c8321e"))
		_r(x + sw - 18.0, 88, 36, 8, Color("e8c04a"))
		_r(x + sw - 18.0, 166, 36, 8, Color("e8c04a"))
	# rolo pendurado com hexagramas
	_r(940, 60, 220, 14, Color("5a3a1a"))
	_r(950, 74, 200, 400, Color("f1e3b8"))
	_r(940, 468, 220, 14, Color("5a3a1a"))
	var codes: Array = [45, 21, 38]
	for k in range(3):
		for rr in range(6):
			var on: bool = ((int(codes[k]) >> rr) & 1) == 1
			var yy: float = 100.0 + k * 125.0 + (5 - rr) * 16.0
			if on:
				_r(990, yy, 120, 8, Color("3a2210"))
			else:
				_r(990, yy, 50, 8, Color("3a2210"))
				_r(1060, yy, 50, 8, Color("3a2210"))
	# mesa
	_r(560, 520, 340, 20, Color("4a2a14"))
	_r(580, 540, 14, 80, Color("3a200f"))
	_r(866, 540, 14, 80, Color("3a200f"))
	_ell(700, 512, 18, 7, Color("e8e0d0"))


# ---- 3. gabinete de Leibniz
func _s_study() -> void:
	_grad(0, 0, 1280, 620, Color("3b2a22"), Color("23160f"))
	_r(0, 610, 1280, 110, Color("2d1d12"))
	for i in range(8):
		_l(0, 610.0 + i * 15.0, 1280, 610.0 + i * 15.0, Color("1c110b"), 2.0)
	# estante
	_r(40, 110, 430, 500, Color("2a1a10"))
	var cols: Array = ["8a2a2a", "2a5a8a", "3a7a4a", "a8782a", "5a3a7a", "7a4a2a"]
	for row in range(4):
		var y0: float = 130.0 + row * 118.0
		_r(52, y0 + 98.0, 406, 8, Color("4a2e1a"))
		var x: float = 56.0
		var i: int = 0
		while x < 440.0:
			var w: float = 18.0 + _hash(row * 31 + i) * 14.0
			var h: float = 64.0 + _hash(row * 17 + i * 3) * 30.0
			_r(x, y0 + 98.0 - h, w, h, Color(str(cols[(i + row) % cols.size()])))
			_r(x + 3.0, y0 + 98.0 - h + 8.0, w - 6.0, 3.0, Color(1, 0.9, 0.6, 0.5))
			x += w + 2.0
			i += 1
	# janela com lua
	_r(860, 90, 300, 320, Color("1b120c"))
	_grad(874, 104, 1146, 396, Color("0d1630"), Color("2a3a6a"))
	_c(1070, 190, 32, Color("fff1c4"))
	_stars(7, 160.0)
	_l(1010, 104, 1010, 396, Color("1b120c"), 6.0)
	_l(874, 250, 1146, 250, Color("1b120c"), 6.0)
	# mesa, papéis e vela
	_r(640, 520, 560, 24, Color("4a2e1a"))
	_r(660, 544, 16, 80, Color("3a200f"))
	_r(1160, 544, 16, 80, Color("3a200f"))
	_r(770, 504, 90, 18, Color("f1e3b8"))
	_txt(780, 518, "1 0 1 1", 14, Color("2a1d18"))
	_r(1040, 478, 22, 42, Color("f5efe3"))
	_flame(1051, 478, 1.0)
	_r(1000, 520, 100, 6, Color("a8782a"))
	# dígitos flutuando
	for i in range(7):
		var u: float = fposmod(t * 0.18 + float(i) * 0.14, 1.0)
		var x2: float = 700.0 + float(i) * 70.0 + sin(t + float(i)) * 8.0
		var y2: float = 470.0 - u * 230.0
		var ch: String = "1" if (i + int(t * 1.5)) % 2 == 0 else "0"
		_txt(x2, y2, ch, 30, Color(1.0, 0.8, 0.3, sin(u * PI) * 0.9))


# ---- 4. caverna do oráculo
func _s_cave(open: bool) -> void:
	_grad(0, 0, 1280, 720, Color("1a1620"), Color("0b0a10"))
	for i in range(12):
		var x: float = float(i) * 112.0 + 30.0
		var h: float = 60.0 + float((i * 37) % 70)
		_pp([x - 34.0, 0, x + 34.0, 0, x, h], Color("2a2432"))
	_pp([0, 720, 0, 620, 200, 645, 420, 610, 700, 655, 980, 615, 1280, 645, 1280, 720], Color("221d29"))
	# brilho
	if open:
		for k in range(7):
			_c(640, 420, 330.0 - k * 42.0, Color(1.0, 0.85, 0.45, 0.07 + 0.025 * k))
	# batente de pedra em arco
	_r(480, 300, 320, 330, Color("5a5566"))
	_c(640, 300, 160, Color("5a5566"))
	if open:
		_r(505, 300, 270, 330, Color("fff1c4"))
		_c(640, 300, 135, Color("fff1c4"))
		for k in range(8):
			var a: float = -PI * 0.5 + (float(k) - 3.5) * 0.18
			_l(640, 430, 640.0 + cos(a) * 520.0, 430.0 + sin(a) * 520.0, Color(1, 0.95, 0.7, 0.10), 18.0)
		_pp([505, 300, 535, 320, 535, 610, 505, 630], Color("3a3d49"))
		_pp([775, 300, 745, 320, 745, 610, 775, 630], Color("3a3d49"))
	else:
		_r(505, 300, 270, 330, Color("4a4f5c"))
		_c(640, 300, 135, Color("4a4f5c"))
		_l(640, 165, 640, 630, Color("2e323c"), 3.0)
		# trigrama gravado na porta
		for k in range(3):
			var on: bool = k != 1
			if on:
				_r(590, 380.0 + k * 26.0, 100, 10, Color("a8a2b4"))
			else:
				_r(590, 380.0 + k * 26.0, 40, 10, Color("a8a2b4"))
				_r(650, 380.0 + k * 26.0, 40, 10, Color("a8a2b4"))
		_c(740, 480, 8, Color("c9b06a"))
	for x in [330.0, 950.0]:
		_r(x - 5.0, 440, 10, 80, Color("3a2a1a"))
		_flame(x, 440, 1.4)


# ---- 5. chuva de bits
func _s_rain() -> void:
	_grad(0, 0, 1280, 720, Color("02060e"), Color("06182a"))
	for col in range(42):
		var x: float = 12.0 + float(col) * 30.5
		var spd: float = 60.0 + _hash(col) * 140.0
		var off: float = _hash(col + 100) * 900.0
		var head: float = fposmod(t * spd + off, 900.0) - 100.0
		for k in range(14):
			var y: float = head - float(k) * 26.0
			if y < -20.0 or y > 740.0:
				continue
			var ch: String = "1" if (col * 7 + k * 3 + int(t * 2.0 + float(k))) % 2 == 0 else "0"
			var a: float = clampf(1.0 - float(k) / 14.0, 0.0, 1.0)
			var c: Color = Color("c8ffd8") if k == 0 else Color(0.2, 1.0, 0.5, a * 0.8)
			_txt(x, y, ch, 24, c)


# ---- 6. oficina de Babbage
func _s_workshop() -> void:
	_bricks(0, 610, Color("5b3b30"), Color("3c2620"))
	_r(0, 610, 1280, 110, Color("3a2a20"))
	for i in range(8):
		_l(0, 610.0 + i * 15.0, 1280, 610.0 + i * 15.0, Color("261a14"), 2.0)
	# janela com Londres
	_r(70, 90, 250, 330, Color("24150f"))
	_grad(84, 104, 306, 406, Color("9aa6b4"), Color("c8c2b0"))
	_pp([84, 406, 84, 340, 120, 330, 120, 310, 150, 310, 150, 340, 200, 330, 230, 350, 260, 320, 306, 340, 306, 406], Color("4a4d58"))
	for k in range(3):
		var sy: float = 320.0 - fposmod(t * 12.0 + k * 40.0, 120.0)
		_c(135.0 + sin(t + k) * 8.0, sy, 10.0 + k * 3.0, Color(0.8, 0.8, 0.8, 0.25))
	_l(195, 104, 195, 406, Color("24150f"), 6.0)
	# lampião a gás
	_r(1180, 120, 8, 120, Color("1c1c1c"))
	_c(1184, 118, 60, Color(1.0, 0.85, 0.5, 0.12))
	_c(1184, 118, 14, Color("ffe9a0"))
	# a Máquina Analítica
	_r(450, 575, 380, 40, Color("6a4a1a"))
	_r(470, 170, 340, 26, Color("a07a2a"))
	for col in range(3):
		var cx: float = 540.0 + col * 100.0
		_r(cx - 36.0, 196, 72, 380, Color("3a2a14"))
		for j in range(5):
			var dir: float = 1.0 if (j + col) % 2 == 0 else -1.0
			_gear(cx, 240.0 + j * 72.0, 30.0, 10, t * 0.8 * dir, Color("c49a3a"))
	# fita de cartões entrando na máquina
	for k in range(9):
		var x: float = 120.0 + float(k) * 46.0 - fposmod(t * 30.0, 46.0)
		if x > 440.0:
			continue
		_r(x, 120, 38, 52, Color("e8dcb8"))
		for h in range(4):
			if int(_hash(k + int(t * 0.65) * 5 + h) * 10.0) % 2 == 0:
				_c(x + 10.0 + (h % 2) * 18.0, 136.0 + int(h / 2.0) * 22.0, 4.0, Color("2b2418"))
	_l(120, 172, 470, 172, Color("a07a2a"), 4.0)
	# manivela
	_c(850, 440, 46, Color("a07a2a"))
	_c(850, 440, 36, Color("3a2a14"))
	for k in range(6):
		var a: float = t * 0.9 + k * PI / 3.0
		_l(850, 440, 850.0 + cos(a) * 46.0, 440.0 + sin(a) * 46.0, Color("c49a3a"), 5.0)


# ---- 7. tear de Jacquard
func _s_loom() -> void:
	_grad(0, 0, 1280, 720, Color("2a1c14"), Color("120c08"))
	_r(0, 640, 1280, 80, Color("1c120c"))
	_r(410, 60, 36, 580, Color("5a3a22"))
	_r(834, 60, 36, 580, Color("5a3a22"))
	_r(390, 50, 500, 40, Color("6a4628"))
	# corrente de cartões
	for k in range(9):
		var y: float = 110.0 + float(k) * 66.0 - fposmod(t * 22.0, 66.0)
		if y > 420.0:
			continue
		_r(520, y, 240, 54, Color("e8dcb8"))
		_l(520, y + 54.0, 760, y + 54.0, Color("a89868"), 2.0)
		for h in range(10):
			if int(_hash(k + int(t * 0.33) * 7 + h * 5) * 10.0) % 2 == 0:
				_c(540.0 + h * 21.0, y + 27.0, 5.0, Color("2b2418"))
	# fios
	for i in range(30):
		var x: float = 456.0 + float(i) * 13.0
		_l(x, 420, x, 560, Color(0.9, 0.8, 0.6, 0.55), 1.5)
	# tecido
	_r(456, 560, 380, 80, Color("3a2a1e"))
	for r in range(4):
		for c in range(19):
			var cc: Color = Color("c8423a") if (r + c) % 2 == 0 else Color("e8c04a")
			if (c * 3 + r) % 5 == 0:
				cc = Color("3a6fb4")
			_r(458.0 + c * 20.0, 562.0 + r * 19.0, 18, 17, cc)


# ---- 8. sonho de Ada: música e poesia
func _s_ada_dream() -> void:
	_grad(0, 0, 1280, 720, Color("1b1038"), Color("40205e"))
	_stars(50, 500.0)
	_r(0, 640, 1280, 80, Color("120a24"))
	_gear(1030, 600, 80, 12, t * 0.4, Color("5a3a8a"))
	_gear(930, 640, 50, 9, -t * 0.6, Color("6a4a9a"))
	_c(1030, 600, 150, Color(1.0, 0.85, 0.5, 0.05))
	# notas musicais
	for i in range(9):
		var u: float = fposmod(t * 0.13 + float(i) * 0.112, 1.0)
		var x: float = 560.0 + float(i) * 62.0 + sin(t * 1.5 + float(i)) * 24.0
		var y: float = 620.0 - u * 560.0
		var col: Color = Color(1.0, 0.85, 0.4, sin(u * PI))
		_ell(x, y, 11, 8, col)
		_l(x + 10.0, y, x + 10.0, y - 38.0, col, 3.0)
		_pp([x + 10.0, y - 38.0, x + 26.0, y - 26.0, x + 10.0, y - 28.0], col)
	# versos (barras de texto) surgindo da máquina
	for ln in range(4):
		var a: float = clampf(sin(t * 0.8 - float(ln) * 0.5) * 0.8 + 0.3, 0.1, 0.9)
		var x0: float = 760.0 + (ln % 2) * 30.0
		var y0: float = 160.0 + ln * 46.0
		for wd in range(5):
			var w: float = 24.0 + _hash(ln * 9 + wd) * 40.0
			_r(x0, y0, w, 10, Color(0.55, 0.9, 0.85, a))
			x0 += w + 10.0


# ---- 9. escritório de Boole
func _s_boole() -> void:
	_grad(0, 0, 1280, 620, Color("d8c7a3"), Color("b8a37e"))
	_r(0, 420, 1280, 200, Color("6b4a32"))
	_r(0, 612, 1280, 108, Color("3a2a1c"))
	for i in range(10):
		_l(0, 612.0 + i * 12.0, 1280, 612.0 + i * 12.0, Color("2a1d12"), 2.0)
	# janela de dia
	_r(70, 90, 250, 290, Color("5a3a22"))
	_grad(84, 104, 306, 366, Color("9ccfff"), Color("e8f4ff"))
	_pp([84, 366, 84, 320, 160, 300, 240, 325, 306, 305, 306, 366], Color("5a9a4a"))
	_l(195, 104, 195, 366, Color("5a3a22"), 6.0)
	# lousa
	_r(690, 70, 520, 330, Color("5a3a22"))
	_r(704, 84, 492, 302, Color("24493a"))
	var ch: Color = Color(1, 1, 1, 0.88)
	_txt(730, 150, "V = 1        F = 0", 34, ch)
	_txt(730, 215, "x . y      (E)", 34, ch)
	_txt(730, 280, "x + y      (OU)", 34, ch)
	_txt(730, 345, "1 - x      (NAO)", 34, ch)
	# mesa e livro
	_r(470, 520, 480, 24, Color("4a2e1a"))
	_r(490, 544, 16, 76, Color("3a200f"))
	_r(914, 544, 16, 76, Color("3a200f"))
	_r(560, 484, 150, 36, Color("7a2a2a"))
	_r(560, 484, 150, 6, Color("e8c04a"))
	_txt(566, 510, "LEIS DO PENSAMENTO", 11, Color("f5e6b0"))
	_c(800, 505, 9, Color("1c1c1c"))
	_l(800, 500, 840, 470, Color("f5efe3"), 3.0)


# ---- 10. painel de relés (Shannon)
func _s_relays() -> void:
	_grad(0, 0, 1280, 720, Color("0b1730"), Color("142a52"))
	_r(130, 90, 1020, 520, Color("1c2438"))
	_r(130, 90, 1020, 520, Color(0, 0, 0, 0))
	draw_rect(Rect2(130, 90, 1020, 520), Color("5a6a8a"), false, 4.0)
	for rw in range(4):
		for cl in range(8):
			var x: float = 200.0 + cl * 120.0
			var y: float = 170.0 + rw * 100.0
			_c(x, y, 30, Color("2a3248"))
			draw_arc(Vector2(x, y), 22.0, 0.0, TAU, 20, Color("c8803a"), 5.0)
			var lit: bool = (cl * 3 + rw * 5 + int(t * 2.0)) % 4 == 0
			_c(x, y - 44.0, 7.0, Color("ffe066") if lit else Color("3a3a2a"))
			if lit:
				_c(x, y - 44.0, 16.0, Color(1.0, 0.9, 0.3, 0.2))
			_l(x + 30.0, y, x + 90.0, y, Color("3a8a5a"), 2.0)
	for i in range(11):
		var x2: float = 170.0 + float(i) * 90.0
		_r(x2, 570, 22, 26, Color("3a4258"))
		var up: bool = (i + int(t)) % 3 != 0
		_r(x2 + 6.0, 562.0 if up else 580.0, 10, 16, Color("e8c04a") if up else Color("8a8a8a"))


# ---- 11. laboratório do Harvard Mark II
func _s_mark2() -> void:
	_grad(0, 0, 1280, 620, Color("46564f"), Color("2b3732"))
	_r(0, 612, 1280, 108, Color("1f2824"))
	for i in range(5):
		var x: float = 70.0 + i * 235.0
		_r(x, 110, 210, 500, Color("5a6a64"))
		draw_rect(Rect2(x, 110, 210, 500), Color("2a3430"), false, 4.0)
		if i % 2 == 0:
			for rl in range(2):
				var cx: float = x + 55.0 + rl * 100.0
				_c(cx, 160, 34, Color("1c2420"))
				for k in range(3):
					var a: float = t * 2.0 * (1.0 if rl == 0 else -1.0) + k * TAU / 3.0
					_l(cx, 160, cx + cos(a) * 30.0, 160.0 + sin(a) * 30.0, Color("8a9a94"), 3.0)
		for rr in range(6):
			for cc in range(6):
				var lit: bool = sin(t * 3.0 + float(i) * 7.0 + float(rr) * 3.1 + float(cc) * 1.7) > 0.55
				_c(x + 28.0 + cc * 31.0, 260.0 + rr * 44.0, 8.0, Color("ffd24a") if lit else Color("2a2a1c"))
	_c(1180, 62, 36, Color("e8e0d0"))
	var a2: float = t * 0.5
	_l(1180, 62, 1180.0 + cos(a2) * 26.0, 62.0 + sin(a2) * 26.0, Color("1c1c1c"), 3.0)
	_l(1180, 62, 1180.0 + cos(a2 * 12.0) * 30.0, 62.0 + sin(a2 * 12.0) * 30.0, Color("1c1c1c"), 2.0)


# ---- 12. diário com a mariposa (primeiro bug)
func _s_bug_log() -> void:
	_grad(0, 0, 1280, 720, Color("3a2a1e"), Color("1f150e"))
	_r(250, 40, 780, 640, Color("f3ead2"))
	_l(320, 40, 320, 680, Color("d36a6a"), 3.0)
	for i in range(15):
		_l(250, 110.0 + i * 38.0, 1030, 110.0 + i * 38.0, Color("a9c4e0"), 2.0)
	var ink: Color = Color("27396a")
	_txt(350, 100, "9 / 9      15h45", 28, ink)
	_txt(350, 176, "Relé nº 70, Painel F:", 28, ink)
	_txt(350, 214, "mariposa encontrada", 28, ink)
	_txt(350, 252, "presa entre os contatos.", 28, ink)
	_txt(350, 560, "Primeiro caso real de", 30, Color("a82a2a"))
	_txt(350, 600, "bug encontrado.", 30, Color("a82a2a"))
	# mariposa colada com fita
	var fl: float = 1.0 + sin(t * 7.0) * 0.04
	_pp([700, 330, 820, 300, 850, 400, 780, 420, 700, 400], Color(0.4, 0.3, 0.2, 0.0))
	_ell(760.0, 395.0, 70.0 * fl, 38.0, Color("b89a6a"))
	_ell(900.0, 395.0, 70.0 * fl, 38.0, Color("b89a6a"))
	_ell(780.0, 430.0, 46.0, 26.0, Color("9a7c4e"))
	_ell(880.0, 430.0, 46.0, 26.0, Color("9a7c4e"))
	_c(740, 390, 9, Color("6a4a2a"))
	_c(920, 390, 9, Color("6a4a2a"))
	_ell(830.0, 400.0, 11.0, 50.0, Color("5a3e22"))
	_pp([826, 350, 800, 310, 806, 306, 830, 346], Color("5a3e22"))
	_pp([834, 350, 860, 310, 854, 306, 830, 346], Color("5a3e22"))
	_pp([660, 360, 720, 350, 722, 372, 662, 382], Color(1.0, 0.95, 0.5, 0.55))
	_pp([940, 360, 1000, 372, 998, 394, 938, 382], Color(1.0, 0.95, 0.5, 0.55))


# ---- 13/14. Bletchley Park
func _s_bletchley(dawn: bool) -> void:
	if dawn:
		_grad(0, 0, 1280, 720, Color("ff9a5a"), Color("ffe6a8"))
		_c(640, 560, 130, Color("fff4c8"))
	else:
		_grad(0, 0, 1280, 720, Color("060b1f"), Color("1d2a4f"))
		_stars(60, 360.0)
		_c(1080, 120, 48, Color("fff1c4"))
	var dark: Color = Color("2a2a3c") if dawn else Color("0c1020")
	for i in range(22):
		var x: float = float(i) * 62.0 - 10.0
		var h: float = 90.0 + float((i * 53) % 60)
		_pp([x, 600, x + 62.0, 600, x + 31.0, 600.0 - h], Color("1f3a2a") if not dawn else Color("3a5a3a"))
	# casarão
	_r(240, 380, 440, 220, dark)
	_r(210, 340, 90, 260, dark)
	_r(620, 340, 90, 260, dark)
	_pp([200, 340, 310, 340, 255, 270], dark)
	_pp([610, 340, 720, 340, 665, 270], dark)
	_pp([240, 380, 680, 380, 460, 300], dark)
	var lit: Color = Color("ffd978") if not dawn else Color("c8a86a")
	for r in range(3):
		for c in range(7):
			if (r * 5 + c * 3) % 4 != 0:
				_r(262.0 + c * 58.0, 400.0 + r * 56.0, 24, 32, lit)
	# barracões
	for k in range(2):
		var x2: float = 770.0 + k * 230.0
		_r(x2, 500, 200, 100, dark)
		_pp([x2 - 10.0, 500, x2 + 210.0, 500, x2 + 100.0, 450], dark)
		for w in range(3):
			_r(x2 + 22.0 + w * 62.0, 530, 30, 26, lit)
	_r(0, 598, 1280, 122, Color("0a1410") if not dawn else Color("2a3a2a"))
	for i in range(30):
		_l(float(i) * 44.0, 612, float(i) * 44.0, 650, Color("2a2a2a"), 3.0)
	_l(0, 622, 1280, 622, Color("2a2a2a"), 2.0)
	_l(0, 640, 1280, 640, Color("2a2a2a"), 2.0)
	if not dawn:
		for k in range(2):
			var base: Vector2 = Vector2(130.0 if k == 0 else 1150.0, 598.0)
			var a: float = -PI * 0.5 + sin(t * 0.6 + k * 2.0) * 0.55
			var pts := PackedVector2Array([base, base + Vector2(cos(a - 0.07), sin(a - 0.07)) * 900.0, base + Vector2(cos(a + 0.07), sin(a + 0.07)) * 900.0])
			draw_colored_polygon(pts, Color(1, 1, 0.85, 0.10))


# ---- 15. cabana com Enigma, lousa e fita
func _s_hut() -> void:
	_r(0, 0, 1280, 620, Color("4a3a2c"))
	for i in range(22):
		_l(float(i) * 60.0, 0, float(i) * 60.0, 620, Color("33271d"), 2.0)
	_r(0, 612, 1280, 108, Color("2a1f16"))
	# fita de papel de Turing na parede
	_r(0, 30, 1280, 56, Color("e8e0cc"))
	var seq: String = "1011_0100_"
	for i in range(23):
		var x: float = float(i) * 56.0
		_l(x, 30, x, 86, Color("8a826c"), 2.0)
		_txt(x + 20.0, 70.0, seq[i % seq.length()], 34, Color("2b2418"))
	var hi: int = int(fposmod(t * 1.2, 22.0))
	draw_rect(Rect2(float(hi) * 56.0, 28, 56, 60), Color("d9342a"), false, 4.0)
	_pp([float(hi) * 56.0 + 18.0, 100, float(hi) * 56.0 + 38.0, 100, float(hi) * 56.0 + 28.0, 90], Color("d9342a"))
	# janela
	_r(70, 130, 170, 190, Color("24180e"))
	_grad(82, 142, 228, 308, Color("0d1630"), Color("2a3a6a"))
	_c(190, 190, 16, Color("fff1c4"))
	_l(155, 142, 155, 308, Color("24180e"), 5.0)
	# lousa com cifra
	_r(380, 130, 380, 250, Color("5a3a22"))
	_r(392, 142, 356, 226, Color("24493a"))
	var ch: Color = Color(1, 1, 1, 0.9)
	_txt(410, 200, "H Q L J P D", 38, ch)
	_txt(410, 260, "-3 -3 -3 -3 -3 -3", 24, Color(1, 0.85, 0.4, 0.9))
	_txt(410, 330, "E N I G M A", 38, Color(0.6, 1, 0.7, 0.95))
	# mesa e Enigma
	_r(760, 520, 440, 22, Color("5a3a22"))
	_r(776, 542, 14, 78, Color("3a2412"))
	_r(1170, 542, 14, 78, Color("3a2412"))
	_r(790, 430, 380, 92, Color("3a2a1a"))
	_pp([790, 430, 1170, 430, 1150, 392, 810, 392], Color("4a3622"))
	for rt in range(3):
		var rx: float = 900.0 + rt * 70.0
		_c(rx, 392, 24, Color("1c1c20"))
		_c(rx, 392, 20, Color("c8c2b0"))
		_txt(rx - 9.0, 401.0, String.chr(65 + (int(t * 0.8) + rt * 7) % 26), 26, Color("1c1c20"))
	for rw in range(3):
		for k in range(9):
			var lit: bool = (int(t * 3.0) + rw * 4 + k) % 13 == 0
			_c(830.0 + k * 38.0, 450.0 + rw * 22.0, 8.0, Color("ffe066") if lit else Color("1c1c20"))


# ---- 16. lavanderia (frente)
func _s_laundry_front() -> void:
	_r(0, 0, 1280, 600, Color("cfe7ec"))
	for i in range(17):
		_l(float(i) * 80.0, 0, float(i) * 80.0, 600, Color("b9d2d8"), 2.0)
	for j in range(8):
		_l(0, float(j) * 80.0, 1280, float(j) * 80.0, Color("b9d2d8"), 2.0)
	for r in range(2):
		for c in range(16):
			var col: Color = Color("e8eef0") if (r + c) % 2 == 0 else Color("b9c8cf")
			_r(float(c) * 80.0, 600.0 + r * 60.0, 80, 60, col)
	_r(400, 40, 480, 90, Color("2a2438"))
	draw_rect(Rect2(400, 40, 480, 90), Color("ff5fa8"), false, 4.0)
	var fl: float = 0.85 + 0.15 * sin(t * 7.0)
	_txt(400, 104, "LAVANDERIA", 56, Color(1.0, 0.45, 0.75, fl), 480.0, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(5):
		var x: float = 100.0 + float(i) * 190.0
		_r(x, 230, 170, 360, Color("f6f8fa"))
		draw_rect(Rect2(x, 230, 170, 360), Color("9aa8b0"), false, 4.0)
		_r(x, 230, 170, 44, Color("c9d4da"))
		_c(x + 30.0, 252, 9, Color("ff6b6b"))
		_c(x + 62.0, 252, 9, Color("6ab7ff"))
		_c(x + 85.0, 420, 66, Color("9aa8b0"))
		_c(x + 85.0, 420, 56, Color("20344a"))
		for k in range(4):
			var a: float = t * (1.4 + i * 0.25) + k * PI * 0.5
			var cl: Color = [Color("ff6b6b"), Color("6ab7ff"), Color("ffd24a"), Color("8be08b")][k]
			_c(x + 85.0 + cos(a) * 28.0, 420.0 + sin(a) * 28.0, 14.0, cl)
		_c(x + 85.0, 420, 56, Color(1, 1, 1, 0.07))
	# porta dos fundos
	_r(1090, 300, 150, 300, Color("6b4a2e"))
	_r(1102, 312, 126, 276, Color("8a6038"))
	_c(1118, 460, 7, Color("e8c04a"))
	_r(1120, 350, 86, 30, Color("f5efe3"))
	_txt(1120, 372, "SO PESSOAL", 14, Color("2a1d18"), 86.0, HORIZONTAL_ALIGNMENT_CENTER)
	# cestos
	_pp([20, 600, 100, 600, 90, 540, 30, 540], Color("c8a05a"))
	_ell(60.0, 538.0, 30.0, 10.0, Color("ff9fb0"))


# ---- 17. lavanderia (fundos, o culto)
func _s_laundry_back() -> void:
	_grad(0, 0, 1280, 720, Color("1d1230"), Color("0d0818"))
	for j in range(9):
		_l(0, float(j) * 80.0, 1280, float(j) * 80.0, Color(1, 1, 1, 0.04), 2.0)
	_r(0, 640, 1280, 80, Color("120a22"))
	# raios atrás do retrato
	for k in range(14):
		var a: float = float(k) * TAU / 14.0 + t * 0.1
		_pp([640, 215, 640.0 + cos(a - 0.05) * 700.0, 215.0 + sin(a - 0.05) * 700.0, 640.0 + cos(a + 0.05) * 700.0, 215.0 + sin(a + 0.05) * 700.0], Color(1.0, 0.85, 0.4, 0.04))
	_c(640, 215, 120, Color(1.0, 0.85, 0.4, 0.08))
	# moldura dourada
	_r(566, 130, 148, 150, Color("c9a23a"))
	_r(576, 140, 128, 130, Color("2a1d10"))
	_txt(500, 318, "VON NEUMANN", 24, Color("ffd978"), 280.0, HORIZONTAL_ALIGNMENT_CENTER)
	# varal com roupas
	var pts := PackedVector2Array()
	for i in range(65):
		var x: float = float(i) * 20.0
		pts.append(Vector2(x, 70.0 + sin(x / 1280.0 * PI) * 38.0))
	draw_polyline(pts, Color("c8b080"), 3.0)
	var pal: Array = ["ff6b6b", "6ab7ff", "ffd24a", "8be08b", "c9a0ff", "ff9f5a"]
	for i in range(11):
		var x2: float = 70.0 + float(i) * 115.0
		var y2: float = 70.0 + sin(x2 / 1280.0 * PI) * 38.0
		var sw: float = sin(t * 1.3 + float(i)) * 5.0
		var cl: Color = Color(str(pal[i % pal.size()]))
		if i % 3 == 0:
			_pp([x2 - 20.0, y2, x2 + 20.0, y2, x2 + 24.0 + sw, y2 + 30.0, x2 + 12.0 + sw, y2 + 34.0, x2 + 10.0 + sw, y2 + 70.0, x2 - 10.0 + sw, y2 + 70.0, x2 - 12.0 + sw, y2 + 34.0, x2 - 24.0 + sw, y2 + 30.0], cl)
		elif i % 3 == 1:
			_pp([x2 - 16.0, y2, x2 + 16.0, y2, x2 + 14.0 + sw, y2 + 44.0, x2 - 14.0 + sw, y2 + 44.0], cl)
		else:
			_pp([x2 - 12.0, y2, x2 + 12.0, y2, x2 + 12.0 + sw, y2 + 40.0, x2 + 2.0 + sw, y2 + 52.0, x2 - 12.0 + sw, y2 + 40.0], cl)
	# altar
	_r(440, 530, 400, 22, Color("4a2e1a"))
	_r(460, 552, 360, 90, Color("8a1f2a"))
	_r(460, 552, 360, 8, Color("e8c04a"))
	for x3 in [520.0, 760.0]:
		_r(x3 - 8.0, 480, 16, 50, Color("f5efe3"))
		_flame(x3, 480, 1.1)


## Sala dos Guardiões do Tempo: relógios, engrenagens e um grande portal.
func _s_guardians() -> void:
	_grad(0, 0, 1280, 720, Color("0a1426"), Color("16304a"))
	_stars(60, 380.0)
	_r(0, 600, 1280, 120, Color("0d1b2e"))
	for i in range(8):
		_l(float(i) * 180.0, 600, float(i) * 180.0 - 60.0, 720, Color("1d3a58"), 2.0)
	# portal circular no centro
	for k in range(5):
		var rr: float = 170.0 - float(k) * 26.0
		_c(640, 330, rr, Color(0.35, 0.8, 0.9, 0.10 + 0.05 * float(k)))
	_gear(640, 330, 120.0, 16, t * 0.25, Color("2a5a74"))
	_c(640, 330, 70, Color("0a1426"))
	_c(640, 330, 8, Color("8fd3c8"))
	var a1: float = t * 0.8
	var a2: float = t * 0.1
	_l(640, 330, 640 + cos(a1) * 62.0, 330 + sin(a1) * 62.0, Color("e8fffb"), 4.0)
	_l(640, 330, 640 + cos(a2) * 40.0, 330 + sin(a2) * 40.0, Color("e8fffb"), 6.0)
	# relógios nas laterais, cada um com hora diferente
	for j in range(3):
		var cx: float = 150.0 + float(j) * 110.0
		_c(cx, 150.0 + float(j) * 40.0, 44, Color("1d3a58"))
		_c(cx, 150.0 + float(j) * 40.0, 36, Color("e8fffb"))
		var ang: float = t * (0.4 + 0.3 * float(j))
		_l(cx, 150.0 + float(j) * 40.0, cx + cos(ang) * 30.0, 150.0 + float(j) * 40.0 + sin(ang) * 30.0, Color("0a1426"), 3.0)
		var cx2: float = 1130.0 - float(j) * 110.0
		_c(cx2, 150.0 + float(j) * 40.0, 44, Color("1d3a58"))
		_c(cx2, 150.0 + float(j) * 40.0, 36, Color("e8fffb"))
		_l(cx2, 150.0 + float(j) * 40.0, cx2 + cos(-ang) * 30.0, 150.0 + float(j) * 40.0 + sin(-ang) * 30.0, Color("0a1426"), 3.0)
