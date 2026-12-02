class_name DayEndScreen
extends GameScreen

signal continue_requested

var _session: GameSession

func setup(session: GameSession) -> void:
	_session = session

func _ready() -> void:
	add_backdrop(POV_TEXTURE, 0.70)
	add_vignette(0.6)
	UiKit.panel(self, Vector2(225, 125), Vector2(1085, 615), Color(0.07, 0.065, 0.07, 0.96), Color("#a1784f"), 10)
	UiKit.label(self, "RELATÓRIO DO TURNO", Vector2(285, 168), Vector2(950, 45), 30, UiKit.GOLD)
	UiKit.label(self, ShiftTexts.day_name(_session.current_day).to_upper() + " • EXPEDIENTE ENCERRADO", Vector2(285, 235), Vector2(950, 45), 24, Color("#f0dfc4"))
	UiKit.label(self, "Visitantes atendidos: %d/%d\nErros neste turno: %d\nIntegridade restante: %d/3\nOcorrências acumuladas: %d\n\nA biblioteca permanece fechada. Nenhuma manifestação deve deixar o acervo." % [_session.served, _session.target, _session.day_mistakes, _session.integrity, _session.horror_level], Vector2(300, 310), Vector2(920, 260), 23, Color("#d7c9b5"))
	var text := "INICIAR PRÓXIMA NOITE" if not _session.is_last_day() else "VER DESFECHO"
	UiKit.button(self, "%s  [%s]" % [text, GameSettings.action_key_text("next")], Vector2(530, 640), Vector2(475, 60), _go, Color("#594735"), 20)

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and InputMap.event_is_action(event, "next"):
		get_viewport().set_input_as_handled()
		_go()

func _go() -> void:
	continue_requested.emit()
