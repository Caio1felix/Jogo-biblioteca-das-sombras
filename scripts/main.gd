extends Control
## Raiz do jogo: máquina de estados que troca as telas e aplica as regras de decisão.
## Dados e regras vivem em GameSession / CaseFactory; as telas só mostram e emitem sinais.

enum Phase { TITLE, OPTIONS, BRIEFING, ARRIVAL, SERVICE, RESULT, DAY_END, ENDING, GAME_OVER }

var session: GameSession
var factory: CaseFactory
var phase: Phase = Phase.TITLE
var _screen: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	session = GameSession.new()
	factory = CaseFactory.new()
	session.shift_expired.connect(_on_shift_expired)
	session.patience_expired.connect(_on_patience_expired)
	AudioDirector.start_all()
	_show_title()

func _process(delta: float) -> void:
	if phase == Phase.ARRIVAL or phase == Phase.SERVICE:
		session.tick(delta, phase == Phase.SERVICE)

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_F11:
		_toggle_fullscreen()
	elif key.keycode == KEY_KP_ADD or (key.keycode == KEY_EQUAL and key.shift_pressed):
		GameSettings.zoom_in()
	elif key.keycode == KEY_KP_SUBTRACT or key.keycode == KEY_MINUS:
		GameSettings.zoom_out()
	elif key.keycode == KEY_0 or key.keycode == KEY_KP_0:
		GameSettings.set_zoom(1.0)
	else:
		return
	get_viewport().set_input_as_handled()

func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _swap_screen(screen: Control) -> void:
	if _screen != null:
		remove_child(_screen)
		_screen.queue_free()
	_screen = screen
	add_child(screen)

# ------------------------------------------------------------------ fluxo de telas
func _show_title() -> void:
	phase = Phase.TITLE
	var s := TitleScreen.new()
	s.start_requested.connect(_start_game)
	s.options_requested.connect(_show_options)
	_swap_screen(s)

func _show_options() -> void:
	phase = Phase.OPTIONS
	var s := OptionsScreen.new()
	s.back_requested.connect(_show_title)
	_swap_screen(s)

func _start_game() -> void:
	session.reset()
	_start_day()

func _start_day() -> void:
	session.start_day()
	factory.begin_day(session.current_day, session.target)
	phase = Phase.BRIEFING
	var s := BriefingScreen.new()
	s.setup(session)
	s.shift_started.connect(_begin_next_customer)
	_swap_screen(s)

func _begin_next_customer() -> void:
	if session.served >= session.target:
		_finish_day()
		return
	session.begin_customer(factory.make_customer(session.served))
	phase = Phase.ARRIVAL
	var s := ArrivalScreen.new()
	s.setup(session, session.customer)
	s.arrived.connect(_show_service)
	_swap_screen(s)

func _show_service() -> void:
	if phase != Phase.ARRIVAL:
		return
	phase = Phase.SERVICE
	var s := ServiceScreen.new()
	s.setup(session, factory, session.customer, true)
	s.decision_made.connect(_on_decision)
	s.next_requested.connect(_continue_after_result)
	_swap_screen(s)

# ------------------------------------------------------------------ regras
func _on_patience_expired() -> void:
	_on_decision(false, true)

func _on_shift_expired() -> void:
	if phase == Phase.ARRIVAL or phase == Phase.SERVICE:
		_game_over("21h55 chegou antes de a cota ser concluída. A biblioteca encerrou o atendimento.")

func _on_decision(approved: bool, timed_out: bool = false) -> void:
	if phase != Phase.SERVICE:
		return
	phase = Phase.RESULT
	AudioDirector.play_sfx("stamp")
	var audit: Dictionary = factory.auditor.audit(session.customer)
	var is_entity := bool(session.customer.get("is_entity", false))
	var should_approve := (not is_entity) and bool(audit.get("valid", false))
	var correct := approved == should_approve
	var released_entity := (not correct) and approved and is_entity
	session.register_decision(correct, released_entity)
	var detail := _explain_case(audit)
	if timed_out:
		detail = "O prazo de atendimento terminou. A rejeição foi aplicada automaticamente.\n\n" + detail
	(_screen as ServiceScreen).show_result(correct, approved, detail, released_entity, session.integrity)

func _explain_case(audit: Dictionary) -> String:
	var c := session.customer
	if bool(c.get("is_entity", false)):
		var id := str(c.get("entity_id", ""))
		return "A presença era uma manifestação: %s.\n\n%s\n\nPista: %s" % [FolkloreData.entity_name(id), FolkloreData.entity_legend(id), FolkloreData.entity_clue(id)]
	var issues: Array = audit.get("issues", [])
	if not issues.is_empty():
		var text := "A documentação apresentava inconsistências:"
		for issue in issues:
			text += "\n• " + str(issue)
		return text
	return "Cadastro ativo, documentos correspondentes e exemplar regular.\nEste empréstimo deveria ser liberado."

func _continue_after_result() -> void:
	if phase != Phase.RESULT:
		return
	if session.integrity <= 0:
		_game_over("A integridade do posto foi comprometida. A entidade atravessou a catraca.")
		return
	if session.shift_remaining <= 0.0:
		_game_over("O relógio chegou a 21h55. O turno terminou sem cumprir a cota.")
		return
	session.served += 1
	if session.served >= session.target:
		_finish_day()
	else:
		_begin_next_customer()

func _finish_day() -> void:
	phase = Phase.DAY_END
	var s := DayEndScreen.new()
	s.setup(session)
	s.continue_requested.connect(_after_day_end)
	_swap_screen(s)

func _after_day_end() -> void:
	if session.is_last_day():
		_show_ending()
	else:
		session.current_day += 1
		_start_day()

func _show_ending() -> void:
	phase = Phase.ENDING
	var s := EndingScreen.new()
	s.setup(session)
	s.menu_requested.connect(_show_title)
	_swap_screen(s)

func _game_over(message: String) -> void:
	if phase == Phase.GAME_OVER:
		return
	phase = Phase.GAME_OVER
	var s := GameOverScreen.new()
	s.setup(session, message)
	s.retry_requested.connect(_start_game)
	s.menu_requested.connect(_show_title)
	_swap_screen(s)
