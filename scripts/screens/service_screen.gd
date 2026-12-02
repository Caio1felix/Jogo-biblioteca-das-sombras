class_name ServiceScreen
extends GameScreen
## Balcão de atendimento (POV): busto do visitante, balão de fala, documentos, terminal e carimbos.
## A tela só emite sinais; quem decide acerto/erro é o Main (GameSession + CaseFactory).

signal decision_made(approved: bool)
signal next_requested

const COUNTER_Y := 666
const VISITOR_CENTER_X := 1110.0
const VISITOR_BOTTOM_Y := 704.0

var _session: GameSession
var _factory: CaseFactory
var _customer: Dictionary
var _animate_entry: bool = true

var _portrait: VisitorPortrait
var _bubble: DialogueBubble
var _tray: DocumentTray
var _terminal: ComputerTerminal
var _decision: DecisionPanel
var _caption_panel: Panel
var _caption_label: Label
var _light_shade: ColorRect
var _base_darkness: float = 0.15
var _flicker_timer: float = 8.0
var _locked: bool = false

func setup(session: GameSession, factory: CaseFactory, customer: Dictionary, animate_entry: bool = true) -> void:
	_session = session
	_factory = factory
	_customer = customer
	_animate_entry = animate_entry

func _ready() -> void:
	_build_world()
	_build_atmosphere()
	var hud := HudBar.new()
	hud.bind(_session)
	add_child(hud)
	_bubble = DialogueBubble.new()
	add_child(_bubble)
	_tray = DocumentTray.new()
	_tray.setup(_customer)
	add_child(_tray)
	_decision = DecisionPanel.new()
	_decision.approved.connect(_on_approve)
	_decision.rejected.connect(_on_reject)
	add_child(_decision)
	_build_caption()
	_terminal = ComputerTerminal.new()
	_terminal.setup(_factory, _session, _customer)
	_terminal.closed.connect(_on_terminal_closed)
	add_child(_terminal)
	# fala do visitante
	var speaker := str(_customer.get("rg", {}).get("name", "DESCONHECIDO"))
	_bubble.say(speaker, str(_customer.get("dialogue", "Boa noite.")), 0.7 if _animate_entry else 0.0)
	if _animate_entry:
		AudioDirector.play_sfx("bell")
		_set_caption("[SOM] Sino do balcão.")

func _build_world() -> void:
	var world := ZoomLayer.new()
	add_child(world)
	var pov := POV_TEXTURE
	var bg := TextureRect.new()
	bg.texture = pov
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = VIEW_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(bg)
	_portrait = VisitorPortrait.new()
	_portrait.setup(str(_customer.get("look", "student_0")))
	world.add_child(_portrait)
	_portrait.enter_to(Vector2(VISITOR_CENTER_X - VisitorPortrait.SIZE.x * 0.5, VISITOR_BOTTOM_Y - VisitorPortrait.SIZE.y), _animate_entry)
	# primeiro plano: o balcão cobre a parte de baixo do busto (visitante "atrás" do balcão)
	var atlas := AtlasTexture.new()
	atlas.atlas = pov
	atlas.region = Rect2(0, COUNTER_Y, 1536, 864 - COUNTER_Y)
	var fg := TextureRect.new()
	fg.texture = atlas
	fg.position = Vector2(0, COUNTER_Y)
	fg.size = Vector2(1536, 864 - COUNTER_Y)
	fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fg.stretch_mode = TextureRect.STRETCH_SCALE
	fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(fg)
	# hotspot do monitor
	var monitor := Button.new()
	monitor.text = "UNIFOR-OS\n[%s] consultar" % GameSettings.action_key_text("computer")
	monitor.position = Vector2(606, 480)
	monitor.size = Vector2(326, 188)
	monitor.focus_mode = Control.FOCUS_NONE
	monitor.add_theme_font_size_override("font_size", 20)
	monitor.add_theme_color_override("font_color", Color(0.55, 0.85, 0.7, 0.55))
	monitor.add_theme_color_override("font_hover_color", Color(0.8, 1.0, 0.9, 1.0))
	var flat := StyleBoxFlat.new()
	flat.bg_color = Color(0.1, 0.35, 0.25, 0.0)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.1, 0.45, 0.3, 0.18)
	hover.border_color = Color(0.4, 0.9, 0.7, 0.6)
	hover.set_border_width_all(2)
	monitor.add_theme_stylebox_override("normal", flat)
	monitor.add_theme_stylebox_override("hover", hover)
	monitor.add_theme_stylebox_override("pressed", hover)
	monitor.pressed.connect(open_computer)
	world.add_child(monitor)

func _build_atmosphere() -> void:
	_base_darkness = 0.10 + 0.045 * float(_session.current_day - 1) + 0.02 * float(_session.horror_level)
	_light_shade = ColorRect.new()
	_light_shade.color = Color(0.02, 0.012, 0.03, _base_darkness)
	_light_shade.size = VIEW_SIZE
	_light_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_light_shade)
	add_vignette(0.55 + 0.05 * float(_session.current_day))

func _build_caption() -> void:
	_caption_panel = UiKit.panel(self, Vector2(556, 806), Vector2(490, 40), Color(0.02, 0.02, 0.025, 0.75), Color("#51453b"), 4)
	_caption_label = UiKit.label(self, "", Vector2(566, 811), Vector2(470, 30), 14, Color("#d4c6b1"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_caption_panel.visible = false

func _set_caption(text: String) -> void:
	if not GameSettings.captions_enabled:
		return
	_caption_panel.visible = true
	_caption_label.text = text

func _process(delta: float) -> void:
	if _bubble != null and not _locked:
		_bubble.set_patience(_session.patience_ratio())
	if GameSettings.flicker_enabled and not _locked:
		_flicker_timer -= delta
		if _flicker_timer <= 0.0:
			_flicker_timer = randf_range(6.0, 14.0) - float(_session.current_day)
			_flicker()

func _flicker() -> void:
	var tw := create_tween()
	for i in 3:
		tw.tween_property(_light_shade, "color:a", minf(_base_darkness + 0.4, 0.9), 0.05)
		tw.tween_property(_light_shade, "color:a", _base_darkness, 0.07)
	_set_caption("[AMBIENTE] As lâmpadas fluorescentes piscam.")

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if _locked:
		if InputMap.event_is_action(event, "next"):
			get_viewport().set_input_as_handled()
			next_requested.emit()
		return
	if _terminal.visible:
		if key.keycode == KEY_ESCAPE:
			_terminal.close()
			get_viewport().set_input_as_handled()
		return
	if InputMap.event_is_action(event, "approve"):
		_on_approve()
	elif InputMap.event_is_action(event, "reject"):
		_on_reject()
	elif InputMap.event_is_action(event, "computer"):
		open_computer()
	elif key.keycode >= KEY_1 and key.keycode <= KEY_4:
		_tray.select(int(key.keycode) - int(KEY_1))
	else:
		return
	get_viewport().set_input_as_handled()

func open_computer() -> void:
	if _locked:
		return
	_terminal.open()

func _on_terminal_closed() -> void:
	_set_caption("[SOM] Ventoinha do computador desacelerando.")

func _on_approve() -> void:
	if not _locked and not _terminal.visible:
		decision_made.emit(true)

func _on_reject() -> void:
	if not _locked and not _terminal.visible:
		decision_made.emit(false)

## Chamado pelo Main depois que a decisão foi avaliada.
func show_result(correct: bool, approved: bool, detail: String, released_entity: bool, integrity: int) -> void:
	_locked = true
	if _terminal.visible:
		_terminal.close()
	_decision.set_enabled(false)
	_tray.apply_stamp(approved)
	if not correct:
		_set_caption("[SOM] A catraca destrava. Algo respira do outro lado do balcão." if released_entity else "[SOM] O carimbo ecoa pelo salão vazio.")
		if released_entity:
			AudioDirector.play_sfx("sting")
		_flash_red()
	else:
		_set_caption("[SOM] Carimbo pressionado sobre o papel.")
	var popup := ResultPopup.new()
	popup.setup(correct, approved, detail, integrity)
	popup.continue_pressed.connect(_on_continue)
	add_child(popup)

func _on_continue() -> void:
	next_requested.emit()

func _flash_red() -> void:
	var flash := ColorRect.new()
	flash.color = Color(0.7, 0.05, 0.05, 0.0)
	flash.size = VIEW_SIZE
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.45, 0.08)
	tw.tween_property(flash, "color:a", 0.0, 0.5)
	tw.tween_callback(flash.queue_free)
