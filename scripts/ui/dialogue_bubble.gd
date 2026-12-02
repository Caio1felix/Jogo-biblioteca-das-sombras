class_name DialogueBubble
extends Control
## Balão de fala do visitante com efeito de máquina de escrever e barra de paciência.

var _name_label: Label
var _text_label: Label
var _bar_fill: ColorRect
var _bar_bg: ColorRect
var _typing: Tween

func _init() -> void:
	position = Vector2(600, 76)
	size = Vector2(800, 176)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	UiKit.panel(self, Vector2.ZERO, size, Color(0.07, 0.065, 0.07, 0.93), Color("#8e7255"), 8)
	_name_label = UiKit.label(self, "", Vector2(24, 12), Vector2(740, 26), 16, UiKit.GOLD)
	_text_label = UiKit.label(self, "", Vector2(24, 42), Vector2(752, 100), 22, Color("#eee0c9"))
	_bar_bg = ColorRect.new()
	_bar_bg.color = Color(0.0, 0.0, 0.0, 0.45)
	_bar_bg.position = Vector2(24, 152)
	_bar_bg.size = Vector2(752, 8)
	add_child(_bar_bg)
	_bar_fill = ColorRect.new()
	_bar_fill.position = Vector2(24, 152)
	_bar_fill.size = Vector2(752, 8)
	add_child(_bar_fill)
	# rabinho do balão apontando para o visitante
	var tail := Polygon2D.new()
	tail.polygon = PackedVector2Array([Vector2(470, 175), Vector2(530, 175), Vector2(500, 214)])
	tail.color = Color(0.07, 0.065, 0.07, 0.93)
	add_child(tail)

func say(speaker: String, line: String, delay: float = 0.0) -> void:
	_name_label.text = "VISITANTE • " + speaker.to_upper()
	_text_label.text = "“" + line + "”"
	_text_label.visible_ratio = 0.0
	if _typing != null and _typing.is_running():
		_typing.kill()
	_typing = create_tween()
	_typing.tween_interval(delay)
	_typing.tween_property(_text_label, "visible_ratio", 1.0, clampf(float(line.length()) * 0.028, 0.6, 2.6))

func set_patience(ratio: float) -> void:
	if _bar_fill == null:
		return
	ratio = clampf(ratio, 0.0, 1.0)
	_bar_fill.size.x = 752.0 * ratio
	_bar_fill.color = Color("#7fae6a") if ratio > 0.5 else (Color("#d9a441") if ratio > 0.25 else Color("#d4574a"))
