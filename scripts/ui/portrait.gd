extends Control
## Retrato de diálogo estilo "Hades": entra deslizando pela lateral, fica em
## cena enquanto o personagem fala e sai deslizando.
## Baseado no DialoguePortrait.gd do pacote de retratos.

const Data = preload("res://scripts/ui/characters.gd")

const ASPECT: float = 800.0 / 1100.0
const DIM_COLOR := Color(0.5, 0.5, 0.58, 1.0)

var id: String = ""
var right: bool = false
var talking: bool = false
var slide_distance: float = 300.0
var duration: float = 0.35
var home: Vector2 = Vector2.ZERO

var _body: TextureRect
var _t: float = 0.0
var _tween: Tween
var _dimmed: bool = false


## view = tamanho da tela; height = altura do retrato.
func setup(p_id: String, p_right: bool, view: Vector2, height: float = 660.0) -> void:
	id = p_id
	right = p_right
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w: float = height * ASPECT
	size = Vector2(w, height)
	var margin: float = 8.0
	home = Vector2(view.x - w - margin if right else margin, view.y - height + 24.0)
	position = home

	_body = TextureRect.new()
	_body.texture = Data.portrait(id)
	_body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_body.stretch_mode = TextureRect.STRETCH_SCALE
	_body.flip_h = right        # interlocutor do lado direito olha para o centro
	_body.size = size
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)


func _process(delta: float) -> void:
	_t += delta
	if _tween == null or not _tween.is_running():
		var bob: float = sin(_t * 9.0) * 3.0 if talking else 0.0
		position.y = lerpf(position.y, home.y + bob, 0.35)


func _out_pos() -> Vector2:
	return home + Vector2((slide_distance if right else -slide_distance), 0.0)


func slide_in(dimmed: bool = false) -> void:
	_dimmed = dimmed
	position = _out_pos()
	modulate = Color(1, 1, 1, 0)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position", home, duration)
	_tween.tween_property(self, "modulate", DIM_COLOR if dimmed else Color(1, 1, 1, 1), duration * 0.6)


## Aparece já no lugar, sem animação (menu, tela final).
func show_now() -> void:
	position = home
	modulate = Color(1, 1, 1, 1)


## Escurece o retrato (quem está ouvindo) ou o destaca (quem está falando).
func set_dim(on: bool) -> void:
	if on == _dimmed:
		return
	_dimmed = on
	var tw := create_tween()
	tw.tween_property(self, "modulate", DIM_COLOR if on else Color(1, 1, 1, 1), 0.2)


func slide_out() -> void:
	talking = false
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "position", _out_pos(), duration)
	_tween.tween_property(self, "modulate:a", 0.0, duration)
	_tween.chain().tween_callback(queue_free)
