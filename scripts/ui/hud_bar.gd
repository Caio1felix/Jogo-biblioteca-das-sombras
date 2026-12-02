class_name HudBar
extends Control
## HUD enxuta no topo: noite/atendimento à esquerda, relógio ao centro, integridade à direita.

const HEART_FULL: Texture2D = preload("res://assets/ui/heart_full.png")
const HEART_EMPTY: Texture2D = preload("res://assets/ui/heart_empty.png")

var _session: GameSession
var _day_label: Label
var _progress_label: Label
var _clock_label: Label
var _hearts: Array[TextureRect] = []
var _last_integrity: int = -1

func bind(session: GameSession) -> void:
	_session = session

func _init() -> void:
	size = Vector2(1536, 62)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	var bar := ColorRect.new()
	bar.color = Color(0.04, 0.03, 0.04, 0.82)
	bar.size = size
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	var line := ColorRect.new()
	line.color = Color("#6f553d")
	line.position = Vector2(0, 61)
	line.size = Vector2(1536, 2)
	add_child(line)
	_day_label = UiKit.label(self, "", Vector2(28, 8), Vector2(520, 26), 18, UiKit.GOLD)
	_progress_label = UiKit.label(self, "", Vector2(28, 34), Vector2(520, 22), 15, UiKit.MUTED)
	_clock_label = UiKit.label(self, "21:00", Vector2(668, 6), Vector2(200, 50), 36, UiKit.CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	for i in 3:
		var h := TextureRect.new()
		h.texture = HEART_FULL
		h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		h.position = Vector2(1384 + i * 44, 12)
		h.size = Vector2(42, 36)
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.pivot_offset = h.size * 0.5
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(h)
		_hearts.append(h)
	UiKit.label(self, "INTEGRIDADE", Vector2(1190, 20), Vector2(180, 24), 13, UiKit.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	refresh()

func _process(_delta: float) -> void:
	refresh()

func refresh() -> void:
	if _session == null or _day_label == null:
		return
	_day_label.text = "UNIFOR • " + ShiftTexts.day_name(_session.current_day).to_upper()
	_progress_label.text = "Atendimento %d de %d" % [mini(_session.served + 1, _session.target), _session.target]
	_clock_label.text = _session.clock_text()
	_clock_label.add_theme_color_override("font_color", Color("#e58b6e") if _session.shift_remaining < 45.0 else UiKit.CREAM)
	if _session.integrity != _last_integrity:
		for i in _hearts.size():
			_hearts[i].texture = HEART_FULL if i < _session.integrity else HEART_EMPTY
		if _last_integrity >= 0 and _session.integrity < _last_integrity:
			var h := _hearts[clampi(_session.integrity, 0, 2)]
			var tw := create_tween()
			tw.tween_property(h, "scale", Vector2(1.5, 1.5), 0.12)
			tw.tween_property(h, "scale", Vector2.ONE, 0.25)
		_last_integrity = _session.integrity
