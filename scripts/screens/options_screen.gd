class_name OptionsScreen
extends GameScreen
## Controles e acessibilidade: remapear teclas, zoom, volumes, legendas, tela cheia e piscadas de luz.

signal back_requested

var _waiting_action: String = ""
var _zoom_label: Label

func _ready() -> void:
	_build()

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	add_backdrop(POV_TEXTURE, 0.72)
	add_vignette(0.6)
	UiKit.panel(self, Vector2(170, 50), Vector2(1196, 764), Color(0.08, 0.075, 0.08, 0.96), Color("#9a7553"), 12)
	UiKit.label(self, "CONTROLES E ACESSIBILIDADE", Vector2(220, 78), Vector2(950, 44), 32, UiKit.GOLD)
	# --- teclas
	UiKit.label(self, "TECLAS — clique em uma ação e pressione a nova tecla", Vector2(220, 140), Vector2(560, 30), 17, UiKit.MUTED)
	for i in GameSettings.ACTIONS.size():
		var action_name: String = GameSettings.ACTIONS[i]
		var y := 190.0 + float(i) * 66.0
		UiKit.label(self, str(GameSettings.ACTION_LABELS[action_name]), Vector2(230, y + 8), Vector2(300, 36), 20)
		UiKit.button(self, GameSettings.action_key_text(action_name), Vector2(530, y), Vector2(220, 50), Callable(self, "_begin_rebind").bind(action_name), Color("#3c4242"), 18)
	# --- áudio
	UiKit.label(self, "ÁUDIO", Vector2(850, 140), Vector2(300, 30), 17, UiKit.MUTED)
	_slider("Música", "music", GameSettings.music_volume, 190.0)
	_slider("Efeitos", "sfx", GameSettings.sfx_volume, 256.0)
	_slider("Ambiência", "ambience", GameSettings.ambience_volume, 322.0)
	# --- visualização
	UiKit.label(self, "VISUALIZAÇÃO", Vector2(220, 480), Vector2(300, 30), 17, UiKit.MUTED)
	UiKit.button(self, "−", Vector2(230, 520), Vector2(52, 48), GameSettings.zoom_out, Color("#3c4242"), 24)
	_zoom_label = UiKit.label(self, "%d%%" % int(round(GameSettings.view_zoom * 100.0)), Vector2(290, 520), Vector2(92, 48), 20, UiKit.CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	UiKit.button(self, "+", Vector2(390, 520), Vector2(52, 48), GameSettings.zoom_in, Color("#3c4242"), 24)
	UiKit.button(self, "RESTAURAR 100%", Vector2(452, 520), Vector2(200, 48), Callable(GameSettings, "set_zoom").bind(1.0), Color("#4b4941"), 15)
	UiKit.label(self, "O zoom amplia cenário e visitante sem aumentar documentos e decisão. Atalhos: + / − e 0. F11 alterna a tela cheia.", Vector2(230, 580), Vector2(520, 70), 15, UiKit.MUTED)
	var fs_text := "SAIR DA TELA CHEIA [F11]" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else "TELA CHEIA [F11]"
	UiKit.button(self, fs_text, Vector2(850, 480), Vector2(420, 50), _toggle_fullscreen, Color("#343f42"), 17)
	UiKit.button(self, "LEGENDAS: " + ("ATIVADAS" if GameSettings.captions_enabled else "DESATIVADAS"), Vector2(850, 544), Vector2(420, 50), _toggle_captions, Color("#4b5145"), 17)
	UiKit.button(self, "PISCADAS DE LUZ: " + ("ATIVADAS" if GameSettings.flicker_enabled else "DESATIVADAS"), Vector2(850, 608), Vector2(420, 50), _toggle_flicker, Color("#4b5145"), 17)
	UiKit.button(self, "VOLTAR", Vector2(220, 730), Vector2(200, 50), _on_back, Color("#504238"), 18)
	if _waiting_action != "":
		UiKit.panel(self, Vector2(430, 360), Vector2(680, 130), Color("#17191d"), UiKit.GOLD, 8)
		UiKit.label(self, "PRESSIONE UMA TECLA PARA \"%s\"  (ESC cancela)" % GameSettings.ACTION_LABELS[_waiting_action], Vector2(450, 390), Vector2(640, 70), 20, Color("#f4e6ce"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

func _slider(title: String, kind: String, value: float, y: float) -> void:
	UiKit.label(self, title, Vector2(850, y), Vector2(160, 30), 19)
	var s := HSlider.new()
	s.position = Vector2(1010, y + 6)
	s.size = Vector2(300, 24)
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.focus_mode = Control.FOCUS_NONE
	s.value_changed.connect(Callable(self, "_on_slider").bind(kind))
	add_child(s)

func _on_slider(value: float, kind: String) -> void:
	GameSettings.set_volume(kind, value)

func _begin_rebind(action_name: String) -> void:
	_waiting_action = action_name
	_build()

func _input(event: InputEvent) -> void:
	if _waiting_action == "":
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if key.keycode != KEY_ESCAPE:
			GameSettings.rebind(_waiting_action, key.keycode)
		_waiting_action = ""
		_build()
		get_viewport().set_input_as_handled()

func _sync_zoom_label(value: float) -> void:
	if is_instance_valid(_zoom_label):
		_zoom_label.text = "%d%%" % int(round(value * 100.0))

func _enter_tree() -> void:
	if not GameSettings.zoom_changed.is_connected(_sync_zoom_label):
		GameSettings.zoom_changed.connect(_sync_zoom_label)

func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_build()

func _toggle_captions() -> void:
	GameSettings.captions_enabled = not GameSettings.captions_enabled
	GameSettings.save_settings()
	_build()

func _toggle_flicker() -> void:
	GameSettings.flicker_enabled = not GameSettings.flicker_enabled
	GameSettings.save_settings()
	_build()

func _on_back() -> void:
	back_requested.emit()
