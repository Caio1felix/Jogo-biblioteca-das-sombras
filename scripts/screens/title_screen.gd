class_name TitleScreen
extends GameScreen

signal start_requested
signal options_requested

func _ready() -> void:
	add_backdrop(POV_TEXTURE, 0.55)
	add_vignette(0.7)
	UiKit.panel(self, Vector2(70, 105), Vector2(720, 650), Color(0.08, 0.07, 0.08, 0.94), Color("#a1784f"), 12)
	UiKit.label(self, "ARQUIVO NOTURNO • UNIFOR", Vector2(112, 142), Vector2(620, 36), 18, UiKit.GOLD)
	UiKit.label(self, "BIBLIOTECA\nDAS SOMBRAS", Vector2(108, 190), Vector2(630, 180), 54, Color("#f1dfc1"))
	UiKit.label(self, "O último turno começa às 21h.\nNem todo visitante está vivo — e nem todo documento é verdadeiro.", Vector2(112, 390), Vector2(615, 85), 22, Color("#c9bba7"))
	UiKit.label(self, "SUSPENSE • TERROR FOLCLÓRICO • SIMULAÇÃO DE ATENDIMENTO", Vector2(112, 500), Vector2(615, 32), 14, Color("#a88e73"))
	UiKit.button(self, "INICIAR TURNO", Vector2(112, 558), Vector2(270, 62), _on_start, Color("#5d4935"), 22)
	UiKit.button(self, "CONTROLES E ACESSIBILIDADE", Vector2(398, 558), Vector2(320, 62), _on_options, Color("#34383a"), 18)
	UiKit.panel(self, Vector2(850, 190), Vector2(600, 485), Color(0.07, 0.07, 0.08, 0.88), Color("#5b493e"), 10)
	UiKit.label(self, "SUA ROTINA", Vector2(890, 225), Vector2(510, 38), 25, Color("#d2a66c"))
	UiKit.label(self, "1. Receba o visitante na entrada.\n\n2. Examine RG, matrícula, ficha do livro e comportamento.\n\n3. Consulte o UNIFOR-OS para cruzar os dados.\n\n4. Carimbe APROVADO ou REJEITADO.\n\n5. Sobreviva aos cinco turnos, de segunda a sexta.", Vector2(890, 280), Vector2(510, 330), 20, Color("#d6c8b3"))

func _on_start() -> void:
	AudioDirector.play_sfx("click")
	start_requested.emit()

func _on_options() -> void:
	AudioDirector.play_sfx("click")
	options_requested.emit()
