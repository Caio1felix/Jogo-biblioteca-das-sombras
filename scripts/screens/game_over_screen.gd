class_name GameOverScreen
extends GameScreen

signal retry_requested
signal menu_requested

var _session: GameSession
var _message: String = ""

func setup(session: GameSession, message: String) -> void:
	_session = session
	_message = message

func _ready() -> void:
	add_backdrop(POV_TEXTURE, 0.88)
	add_vignette(0.8)
	UiKit.panel(self, Vector2(230, 170), Vector2(1075, 520), Color(0.055, 0.045, 0.055, 0.97), Color("#a24b45"), 12)
	UiKit.label(self, "TURNO INTERROMPIDO", Vector2(300, 220), Vector2(935, 58), 36, Color("#df8577"), HORIZONTAL_ALIGNMENT_CENTER)
	UiKit.label(self, _message + "\n\nNoites concluídas: %d/5\nErros acumulados: %d\nIntegridade restante: %d/3" % [_session.current_day - 1, _session.total_mistakes, _session.integrity], Vector2(330, 320), Vector2(875, 200), 23, Color("#e0d2bf"), HORIZONTAL_ALIGNMENT_CENTER)
	UiKit.button(self, "TENTAR NOVAMENTE", Vector2(610, 560), Vector2(315, 58), _retry, Color("#65413d"), 20)
	UiKit.button(self, "MENU PRINCIPAL", Vector2(640, 630), Vector2(255, 44), _menu, Color("#3d3735"), 16)

func _retry() -> void:
	retry_requested.emit()

func _menu() -> void:
	menu_requested.emit()
