class_name EndingScreen
extends GameScreen

signal menu_requested

var _session: GameSession

func setup(session: GameSession) -> void:
	_session = session

func _ready() -> void:
	add_backdrop(POV_TEXTURE, 0.82)
	add_vignette(0.7)
	UiKit.panel(self, Vector2(205, 105), Vector2(1125, 650), Color(0.055, 0.05, 0.06, 0.97), Color("#a1784f"), 12)
	var safe := _session.integrity > 0 and _session.horror_level < 4
	UiKit.label(self, "SEXTA-FEIRA • 21H55", Vector2(265, 148), Vector2(1000, 38), 19, UiKit.GOLD)
	UiKit.label(self, "O ACERVO ESTÁ SEGURO" if safe else "A BIBLIOTECA NÃO ESQUECE", Vector2(265, 210), Vector2(1000, 70), 38, Color("#f0dfc4"), HORIZONTAL_ALIGNMENT_CENTER)
	var text := "Você concluiu os cinco turnos. O acervo permaneceu sob vigilância.\n\nErros cometidos: %d\nIntegridade final: %d/3\nOcorrências liberadas: %d\n\n" % [_session.total_mistakes, _session.integrity, _session.horror_level]
	if _session.total_mistakes == 0:
		text += "Nenhuma falha foi registrada. O jornal publicou apenas a nota de fechamento — e, na estante do fundo, a Caipora deixou uma folha de oferenda."
	elif _session.horror_level >= 4:
		text += "Algumas presenças atravessaram a catraca. Na segunda-feira, o balcão estará vazio — mas o terminal continuará ligado, e alguém assobia entre as estantes."
	else:
		text += "O turno terminou, mas as ocorrências não explicadas foram arquivadas pela direção."
	UiKit.label(self, text, Vector2(310, 315), Vector2(915, 280), 23, Color("#d2c5b2"), HORIZONTAL_ALIGNMENT_CENTER)
	UiKit.button(self, "VOLTAR AO INÍCIO", Vector2(625, 660), Vector2(285, 58), _go, Color("#594735"), 19)

func _go() -> void:
	menu_requested.emit()
