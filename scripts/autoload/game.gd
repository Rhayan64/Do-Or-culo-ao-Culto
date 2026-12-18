extends Node
## Estado global do jogo: progresso salvo e troca de cenas.

const SAVE_PATH := "user://progresso.cfg"
const ENDING_SCENE := "res://scenes/ending.tscn"
const MENU_SCENE := "res://scenes/menu.tscn"

const LEVELS: Array = [
	{"title": "O Oráculo", "sub": "Leibniz e o sistema binário", "scene": "res://scenes/level1.tscn"},
	{"title": "Seria um computador capaz de escrever poesias?", "sub": "Ada Lovelace e os cartões perfurados", "scene": "res://scenes/level2.tscn"},
	{"title": "Verdadeiro ou Falso", "sub": "Boole, Hopper e as portas lógicas", "scene": "res://scenes/level3.tscn"},
	{"title": "A Guerra", "sub": "Alan Turing e a máquina de Turing", "scene": "res://scenes/level4.tscn"},
	{"title": "O Culto", "sub": "Von Neumann, Ritchie, Thompson e Torvalds", "scene": "res://scenes/level5.tscn"},
]

## Maior fase liberada (1 a 5).
var unlocked: int = 1


func _ready() -> void:
	_load()


func complete_level(n: int) -> void:
	unlocked = clampi(maxi(unlocked, n + 1), 1, LEVELS.size())
	_save()


func unlock_all() -> void:
	unlocked = LEVELS.size()
	_save()


func reset_progress() -> void:
	unlocked = 1
	_save()


func go_to_level(n: int) -> void:
	get_tree().change_scene_to_file(LEVELS[n - 1]["scene"])


func next_after(n: int) -> void:
	if n >= LEVELS.size():
		get_tree().change_scene_to_file(ENDING_SCENE)
	else:
		go_to_level(n + 1)


func go_menu() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progresso", "unlocked", unlocked)
	cfg.save(SAVE_PATH)


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		unlocked = clampi(int(cfg.get_value("progresso", "unlocked", 1)), 1, LEVELS.size())
