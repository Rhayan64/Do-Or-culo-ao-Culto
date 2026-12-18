extends Control
## Rosto do personagem-guia (recorte do retrato) mostrado ao lado das
## instruções. Fala (balança), comemora (pulo) ou lamenta (tremida).

const Data = preload("res://scripts/ui/characters.gd")

var mood: String = "neutral":
	set(v):
		mood = v
		_react()
var talking: bool = false

var _img: TextureRect
var _t: float = 0.0
var _tween: Tween


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_img = TextureRect.new()
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.stretch_mode = TextureRect.STRETCH_SCALE
	_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_img)
	resized.connect(_fit)


func setup(id: String, _portrait: bool = true) -> void:
	_img.texture = Data.face(id)
	_fit()


func _fit() -> void:
	_img.size = size
	_img.position = Vector2.ZERO
	_img.pivot_offset = size * 0.5


func _process(delta: float) -> void:
	_t += delta
	if _tween == null or not _tween.is_running():
		var target_y: float = sin(_t * 13.0) * 2.5 if talking else 0.0
		_img.position.y = lerpf(_img.position.y, target_y, 0.4)


func _react() -> void:
	if _img == null:
		return
	if _tween:
		_tween.kill()
	_img.scale = Vector2.ONE
	_img.position = Vector2.ZERO
	match mood:
		"happy":
			_img.modulate = Color(1.06, 1.06, 0.95)
			_tween = create_tween()
			_tween.tween_property(_img, "scale", Vector2(1.14, 1.14), 0.12)
			_tween.tween_property(_img, "scale", Vector2.ONE, 0.16)
		"sad":
			_img.modulate = Color(0.78, 0.82, 0.98)
			_tween = create_tween()
			for i in range(3):
				_tween.tween_property(_img, "position:x", 5.0, 0.04)
				_tween.tween_property(_img, "position:x", -5.0, 0.04)
			_tween.tween_property(_img, "position:x", 0.0, 0.04)
		_:
			_img.modulate = Color(1, 1, 1)
