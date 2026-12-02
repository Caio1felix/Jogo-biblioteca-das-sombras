class_name ResultPopup
extends Control
## Painel de resultado após o carimbo: acerto/erro, explicação e botão de continuar.

signal continue_pressed

var _correct: bool
var _approved: bool
var _detail: String
var _integrity: int

func setup(correct: bool, approved: bool, detail: String, integrity: int) -> void:
	_correct = correct
	_approved = approved
	_detail = detail
	_integrity = integrity

func _init() -> void:
	size = Vector2(1536, 864)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.0)
	shade.size = size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	create_tween().tween_property(shade, "color:a", 0.5, 0.25)
	var edge := Color("#b18c61") if _correct else Color("#a44d48")
	var box := UiKit.panel(self, Vector2(388, 250), Vector2(760, 360), Color(0.055, 0.05, 0.06, 0.98), edge, 10)
	UiKit.label(box, "DECISÃO CORRETA" if _correct else "DECISÃO INCORRETA", Vector2(0, 62), Vector2(760, 46), 30, Color("#a9c78f") if _correct else Color("#e18c7d"), HORIZONTAL_ALIGNMENT_CENTER)
	UiKit.rich_text(box, _detail, Vector2(40, 118), Vector2(680, 140), 18, Color("#e2d7c7"), false, true)
	UiKit.label(box, "Integridade restante: %d/3" % _integrity, Vector2(0, 266), Vector2(760, 26), 16, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var key := GameSettings.action_key_text("next")
	UiKit.button(box, "PRÓXIMO VISITANTE  [%s]" % key, Vector2(210, 300), Vector2(340, 46), _emit_continue, Color("#554634"), 18)
	# carimbo grande que "bate" no topo do painel
	var stamp := Label.new()
	stamp.text = "APROVADO" if _approved else "REJEITADO"
	stamp.add_theme_font_size_override("font_size", 52)
	stamp.add_theme_color_override("font_color", Color("#58b068") if _approved else Color("#d8554a"))
	stamp.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	stamp.add_theme_constant_override("outline_size", 6)
	stamp.size = Vector2(360, 70)
	stamp.position = Vector2(200, -34)
	stamp.pivot_offset = stamp.size * 0.5
	stamp.rotation_degrees = -7.0
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.scale = Vector2(2.2, 2.2)
	box.add_child(stamp)
	create_tween().tween_property(stamp, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not _correct:
		var tw := create_tween()
		for i in 4:
			tw.tween_property(box, "position:x", 388.0 + (8.0 if i % 2 == 0 else -8.0), 0.04)
		tw.tween_property(box, "position:x", 388.0, 0.04)

func _emit_continue() -> void:
	continue_pressed.emit()
