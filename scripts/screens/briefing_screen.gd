class_name BriefingScreen
extends GameScreen

signal shift_started

var _session: GameSession

func setup(session: GameSession) -> void:
	_session = session

func _ready() -> void:
	var day := _session.current_day
	add_backdrop(POV_TEXTURE, 0.64)
	add_vignette(0.6)
	UiKit.panel(self, Vector2(170, 80), Vector2(1195, 710), Color(0.07, 0.065, 0.07, 0.96), Color("#a1784f"), 12)
	UiKit.label(self, "JORNAL UNIVERSITÁRIO • EDIÇÃO NOTURNA", Vector2(220, 112), Vector2(900, 36), 18, UiKit.GOLD)
	UiKit.label(self, ShiftTexts.day_name(day).to_upper() + " — TURNO %d/5" % day, Vector2(220, 160), Vector2(900, 56), 36, Color("#f0dfc4"))
	UiKit.rich_text(self, ShiftTexts.headline(day), Vector2(220, 245), Vector2(1060, 75), 28, Color("#d7c2a1"), false, false)
	UiKit.rich_text(self, ShiftTexts.journal(day), Vector2(220, 335), Vector2(1030, 255), 21, Color("#d0c1ad"), false, true)
	UiKit.panel(self, Vector2(220, 625), Vector2(1020, 64), Color("#282321"), Color("#755b43"), 6)
	UiKit.label(self, "COTA: %d visitantes • FECHAMENTO: 21h55 • INTEGRIDADE: %d/3" % [_session.target, _session.integrity], Vector2(245, 638), Vector2(965, 36), 19, Color("#e4cda8"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	UiKit.button(self, "ASSUMIR O BALCÃO  [%s]" % GameSettings.action_key_text("next"), Vector2(555, 716), Vector2(425, 52), _start, Color("#5d4935"), 20)

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and InputMap.event_is_action(event, "next"):
		get_viewport().set_input_as_handled()
		_start()

func _start() -> void:
	shift_started.emit()
