class_name ArrivalScreen
extends GameScreen
## Visão do mapa: o visitante atravessa a biblioteca até o balcão.

signal arrived

const MAP_TEXTURE: Texture2D = preload("res://assets/library_map.png")
const MAP_Y := 232.0

var _session: GameSession
var _customer: Dictionary
var _walker: VisitorWalker
var _tween: Tween
var _done := false

func setup(session: GameSession, customer: Dictionary) -> void:
	_session = session
	_customer = customer

func _ready() -> void:
	var base := ColorRect.new()
	base.color = Color("#171014")
	base.size = VIEW_SIZE
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	var world := ZoomLayer.new()
	add_child(world)
	var map := TextureRect.new()
	map.texture = MAP_TEXTURE
	map.position = Vector2(0, MAP_Y)
	map.size = Vector2(1536, 398)
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_SCALE
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(map)
	_walker = VisitorWalker.new()
	_walker.setup(str(_customer.get("look", "student_0")))
	_walker.position = Vector2(62, MAP_Y + 212)
	_walker.modulate.a = 0.0
	world.add_child(_walker)
	add_vignette(0.55)
	var hud := HudBar.new()
	hud.bind(_session)
	add_child(hud)
	UiKit.panel(self, Vector2(26, 88), Vector2(620, 92), Color(0.07, 0.055, 0.06, 0.88), Color("#775a43"), 8)
	UiKit.label(self, "PORTARIA INTERNA", Vector2(50, 98), Vector2(560, 26), 15, UiKit.GOLD)
	UiKit.label(self, "Um visitante se aproxima do balcão.", Vector2(50, 126), Vector2(580, 40), 22, UiKit.CREAM)
	UiKit.button(self, "PULAR  [F]", Vector2(1330, 750), Vector2(180, 56), skip, Color("#4b3c32"), 18)
	_tween = create_tween()
	_tween.tween_property(_walker, "modulate:a", 1.0, 0.3)
	_tween.tween_property(_walker, "position", Vector2(150, MAP_Y + 152), 0.5)
	_tween.tween_property(_walker, "position", Vector2(1290, MAP_Y + 152), 2.7)
	_tween.tween_property(_walker, "position", Vector2(1345, MAP_Y + 208), 0.5)
	_tween.tween_callback(_finish)

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F:
		get_viewport().set_input_as_handled()
		skip()

func skip() -> void:
	if _done:
		return
	if _tween != null and _tween.is_running():
		_tween.kill()
	_finish()

func _finish() -> void:
	if _done:
		return
	_done = true
	_walker.moving = false
	arrived.emit()
