class_name ComputerTerminal
extends Control
## UNIFOR-OS: terminal modal com consulta de cadastro (CPF/matrícula/nome), acervo, jornal e protocolo.

signal closed

const TABS := ["CADASTRO", "ACERVO", "JORNAL", "PROTOCOLO"]
const GREEN_TXT := Color("#d4e1d6")

var _factory: CaseFactory
var _session: GameSession
var _customer: Dictionary
var _tab: String = "CADASTRO"
var _content: Control
var _tab_buttons: Dictionary = {}
var _query_input: LineEdit
var _result_view: RichTextLabel
var _registry_query: String = ""
var _registry_result: String = "Digite o CPF, a matrícula ou o nome para consultar o cadastro institucional."
var _catalog_query: String = ""
var _catalog_result: String = "Digite o código de barras, o ISBN ou parte do título para consultar o acervo."

func setup(factory: CaseFactory, session: GameSession, customer: Dictionary) -> void:
	_factory = factory
	_session = session
	_customer = customer
	_registry_query = str(customer.get("rg", {}).get("cpf", ""))
	_catalog_query = str(customer.get("book", {}).get("barcode", ""))

func _init() -> void:
	size = Vector2(1536, 864)
	visible = false

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.025, 0.88)
	shade.size = size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	UiKit.panel(self, Vector2(88, 70), Vector2(1360, 730), Color("#101a1c"), Color("#67877d"), 8)
	UiKit.label(self, "UNIFOR-OS  •  TERMINAL DE CONSULTA", Vector2(122, 90), Vector2(1000, 40), 24, Color("#a9c8b6"))
	UiKit.label(self, "REDE INTERNA / ACERVO CENTRAL", Vector2(122, 128), Vector2(700, 24), 13, Color("#77998a"))
	UiKit.button(self, "FECHAR  [ESC]", Vector2(1230, 88), Vector2(190, 46), close, Color("#633b3a"), 16)
	for i in TABS.size():
		var tab_name: String = TABS[i]
		_tab_buttons[tab_name] = UiKit.button(self, tab_name, Vector2(124 + i * 215, 170), Vector2(205, 46), Callable(self, "show_tab").bind(tab_name), Color("#263337"), 16)
	UiKit.panel(self, Vector2(118, 232), Vector2(1300, 540), Color("#182426"), Color("#3e5f57"), 4)
	_content = Control.new()
	_content.size = size
	add_child(_content)
	show_tab("CADASTRO")

func open() -> void:
	visible = true
	AudioDirector.duck(-6.0)
	if _query_input != null:
		_query_input.grab_focus()

func close() -> void:
	if not visible:
		return
	visible = false
	AudioDirector.duck(0.0)
	closed.emit()

func show_tab(tab_name: String) -> void:
	_tab = tab_name
	for n in _tab_buttons.keys():
		UiKit.style_button(_tab_buttons[n], Color("#3b6654") if n == _tab else Color("#263337"), 16)
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_query_input = null
	_result_view = null
	match _tab:
		"CADASTRO": _build_search_tab("BUSCA POR CPF / MATRÍCULA / NOME", _registry_query, "Ex.: 123.456.789-09 ou 2026000101", _registry_result, true)
		"ACERVO": _build_search_tab("BUSCA POR CÓDIGO DE BARRAS / ISBN / TÍTULO", _catalog_query, "Ex.: 48210377 ou Dom Casmurro", _catalog_result, false)
		"JORNAL": _build_journal_tab()
		_: _build_protocol_tab()

func _build_search_tab(title: String, query: String, placeholder: String, result: String, registry: bool) -> void:
	UiKit.label(_content, title, Vector2(150, 252), Vector2(800, 30), 17, Color("#b8d1c1"))
	_query_input = LineEdit.new()
	_query_input.position = Vector2(150, 290)
	_query_input.size = Vector2(840, 52)
	_query_input.text = query
	_query_input.placeholder_text = placeholder
	_query_input.add_theme_font_size_override("font_size", 19)
	_query_input.add_theme_color_override("font_color", Color("#e1eadf"))
	_query_input.add_theme_stylebox_override("normal", UiKit.button_style(Color("#0d1718"), Color("#648678")))
	_query_input.add_theme_stylebox_override("focus", UiKit.button_style(Color("#101c1d"), Color("#c7a16f")))
	_query_input.text_submitted.connect(Callable(self, "_on_submit").bind(registry))
	_content.add_child(_query_input)
	UiKit.button(_content, "CONSULTAR", Vector2(1010, 290), Vector2(180, 52), Callable(self, "_run_query").bind(registry), Color("#42634f"), 17)
	if registry:
		UiKit.button(_content, "USAR CPF DO RG", Vector2(150, 356), Vector2(230, 40), Callable(self, "_fill").bind(str(_customer.get("rg", {}).get("cpf", "")), true), Color("#344a4d"), 14)
		UiKit.button(_content, "USAR MATRÍCULA DO CARTÃO", Vector2(392, 356), Vector2(290, 40), Callable(self, "_fill").bind(str(_customer.get("card", {}).get("matricula", "")), true), Color("#344a4d"), 14)
		UiKit.label(_content, _factory.registry.stats_text(), Vector2(150, 402), Vector2(1240, 26), 13, Color("#8db29d"))
	else:
		UiKit.button(_content, "USAR CÓDIGO DA FICHA", Vector2(150, 356), Vector2(250, 40), Callable(self, "_fill").bind(str(_customer.get("book", {}).get("barcode", "")), false), Color("#344a4d"), 14)
		UiKit.label(_content, "Compare título, ISBN, autor e a referência ABNT oficial com a ficha do exemplar.", Vector2(420, 362), Vector2(960, 26), 13, Color("#8db29d"))
	UiKit.panel(_content, Vector2(150, 440), Vector2(1240, 310), Color("#0c1516"), Color("#3c6255"), 4)
	_result_view = UiKit.rich_text(_content, result, Vector2(172, 456), Vector2(1196, 280), 18, GREEN_TXT, false, true)

func _on_submit(_text: String, registry: bool) -> void:
	_run_query(registry)

func _fill(value: String, registry: bool) -> void:
	if registry:
		_registry_query = value
	else:
		_catalog_query = value
	_query_input.text = value
	_run_query(registry)

func _run_query(registry: bool) -> void:
	var q := _query_input.text.strip_edges()
	if registry:
		_registry_query = q
		_registry_result = _format_registry(_factory.registry.search(q), q)
		_result_view.text = _registry_result
	else:
		_catalog_query = q
		_catalog_result = _format_catalog(_factory.catalog.search(q), q)
		_result_view.text = _catalog_result
	AudioDirector.play_sfx("click")

func _format_registry(results: Array[Dictionary], query: String) -> String:
	if results.is_empty():
		return "[SEM REGISTRO]\nNenhum cadastro corresponde à consulta: %s\n\nVerifique se o documento foi emitido pela universidade. A busca por CPF usa a Tabela Hash; a busca por matrícula consulta a Árvore Rubro-Negra." % query
	var blocks: Array[String] = []
	for r in results:
		var book := _factory.catalog.find_by_barcode(str(r.get("reserved_barcode", "")))
		blocks.append("[REGISTRO LOCALIZADO]\nNome: %s\nCPF: %s\nMatrícula: %s\nCurso: %s\nSituação: %s\nPeríodo: %s\n\nObra reservada: %s\nISBN: %s\nCódigo de barras: %s" % [r["name"], r["cpf"], r["matricula"], r["course"], r["status"], r["semester"], book.get("title", "—"), book.get("isbn", "—"), book.get("barcode", "—")])
	return "\n\n──────────────\n\n".join(blocks) + "\n\nFonte: base acadêmica local • consulta indexada."

func _format_catalog(results: Array[Dictionary], query: String) -> String:
	if results.is_empty():
		return "[OBRA NÃO ENCONTRADA]\nNenhuma obra do acervo corresponde à consulta: %s\n\nCódigos inexistentes indicam ficha adulterada." % query
	var blocks: Array[String] = []
	for b in results:
		blocks.append("[OBRA LOCALIZADA]\nTítulo: %s\nAutor: %s\nISBN: %s\nCódigo de barras: %s\nReferência ABNT: %s" % [b["title"], b["author"], b["isbn"], b["barcode"], b["abnt"]])
	return "\n\n──────────────\n\n".join(blocks)

func _build_journal_tab() -> void:
	UiKit.label(_content, "JORNAL UNIVERSITÁRIO • " + ShiftTexts.day_name(_session.current_day).to_upper(), Vector2(154, 252), Vector2(1100, 36), 22, UiKit.GOLD)
	UiKit.rich_text(_content, ShiftTexts.headline(_session.current_day), Vector2(154, 304), Vector2(1200, 60), 26, Color("#e2d5c1"), false, false)
	UiKit.rich_text(_content, ShiftTexts.journal(_session.current_day), Vector2(154, 390), Vector2(1200, 340), 20, Color("#c4d2c7"), false, true)

func _build_protocol_tab() -> void:
	UiKit.label(_content, "FLUXO DE VERIFICAÇÃO • GRAFO DE DEPENDÊNCIAS", Vector2(154, 252), Vector2(1100, 36), 22, UiKit.GOLD)
	UiKit.label(_content, _factory.auditor.flow_text(), Vector2(154, 304), Vector2(1200, 50), 25, Color("#a9cfb7"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	var status := "CADEIA ÍNTEGRA" if _factory.auditor.flow_is_valid() else "FALHA NA CADEIA"
	UiKit.rich_text(_content, ShiftTexts.rules(_session.current_day) + "\n\nValidação do grafo neste turno: " + status, Vector2(154, 370), Vector2(1200, 360), 18, Color("#c4d2c7"), false, true)
