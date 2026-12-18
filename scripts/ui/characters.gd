extends RefCounted
## Dados dos personagens e acesso aos retratos (pasta res://retratos).
## A chave do personagem (usada nas falas) pode diferir do nome do arquivo
## do retrato: "ada" usa retratos/personagens/lovelace.png.

const DATA: Dictionary = {
	"leibniz": {"nome": "Leibniz", "accent": "f2c14e", "file": "leibniz"},
	"bouvet": {"nome": "Bouvet", "accent": "9fb4d9", "file": "bouvet"},
	"ada": {"nome": "Ada Lovelace", "accent": "c77dff", "file": "lovelace"},
	"babbage": {"nome": "Charles Babbage", "accent": "e09f3e", "file": "babbage"},
	"boole": {"nome": "George Boole", "accent": "80ed99", "file": "boole"},
	"hopper": {"nome": "Grace Hopper", "accent": "4cc9f0", "file": "hopper"},
	"turing": {"nome": "Alan Turing", "accent": "ff5d73", "file": "turing"},
	"vonneumann": {"nome": "Von Neumann", "accent": "ff9f1c", "file": "vonneumann"},
	"ritchie": {"nome": "Dennis Ritchie", "accent": "3a86ff", "file": "ritchie"},
	"thompson": {"nome": "Ken Thompson", "accent": "2dc653", "file": "thompson"},
	"torvalds": {"nome": "Linus Torvalds", "accent": "ffd60a", "file": "torvalds"},
	"napier": {"nome": "John Napier", "accent": "f4a261", "file": "napier"},
	"protagonista": {"nome": "Dotô", "accent": "7df9ff", "file": "protagonista"},
	"oraculo": {"nome": "Oráculo", "accent": "7fd6ff", "file": "oraculo"},
	"guardiao": {"nome": "Guardião", "accent": "8fd3c8", "file": "guardiao"},
	"demonio": {"nome": "Demônio do Tempo", "accent": "ff4d6d", "file": "demonio"},
}

## Região do rosto dentro do retrato de 800x1100 (para ícones e molduras).
const FACE_REGION := Rect2(206, 168, 388, 388)

static var _cache: Dictionary = {}


static func get_cfg(id: String) -> Dictionary:
	return DATA.get(id, DATA["leibniz"])


static func _file(id: String) -> String:
	return str(get_cfg(id).get("file", id))


static func _load(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_cache[path] = tex
	return tex


## Retrato de corpo (busto), PNG com fundo transparente.
static func portrait(id: String) -> Texture2D:
	return _load("res://retratos/personagens/%s.png" % _file(id))


## Halo de raios opcional (pode ser null).

## Só o rosto, recortado do retrato.
static func face(id: String) -> Texture2D:
	var key: String = "face:" + id
	if _cache.has(key):
		return _cache[key]
	var base: Texture2D = portrait(id)
	var out: Texture2D = null
	if base != null:
		var at := AtlasTexture.new()
		at.atlas = base
		var sx: float = float(base.get_width()) / 800.0
		var sy: float = float(base.get_height()) / 1100.0
		at.region = Rect2(FACE_REGION.position.x * sx, FACE_REGION.position.y * sy, FACE_REGION.size.x * sx, FACE_REGION.size.y * sy)
		out = at
	_cache[key] = out
	return out
