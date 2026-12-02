class_name DocumentTray
extends Control
## Bandeja de conferência com quatro "papéis": RG, matrícula, ficha do livro e observação.

signal document_selected(index: int)

const TAB_TITLES := ["1 RG", "2 MATRÍCULA", "3 LIVRO", "4 OBSERVAÇÃO"]

var _customer: Dictionary = {}
var _selected: int = 0
var _tab_buttons: Array[Button] = []
var _paper: Panel
var _text: RichTextLabel
var _photo: TextureRect
var _photo_frame: Panel
var _stamp: Label

func _init() -> void:
	position = Vector2(20, 560)
	size = Vector2(520, 290)

func setup(customer: Dictionary) -> void:
	_customer = customer

func _ready() -> void:
	UiKit.panel(self, Vector2.ZERO, size, Color(0.075, 0.065, 0.06, 0.94), Color("#a17b52"), 8)
	UiKit.label(self, "BANDEJA DE CONFERÊNCIA", Vector2(20, 8), Vector2(300, 24), 15, UiKit.GOLD)
	for i in 4:
		var b := UiKit.button(self, TAB_TITLES[i], Vector2(14 + i * 125, 36), Vector2(120, 38), Callable(self, "select").bind(i), Color("#373230"), 13)
		_tab_buttons.append(b)
	_paper = Panel.new()
	_paper.position = Vector2(14, 84)
	_paper.size = Vector2(492, 192)
	var style := StyleBoxFlat.new()
	style.bg_color = UiKit.PAPER
	style.border_color = Color("#b49a6a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 6
	_paper.add_theme_stylebox_override("panel", style)
	add_child(_paper)
	_photo_frame = UiKit.panel(_paper, Vector2(12, 12), Vector2(96, 126), Color("#cdbf9e"), Color("#6a5638"), 2)
	_photo = TextureRect.new()
	_photo.position = Vector2(3, 3)
	_photo.size = Vector2(90, 120)
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_SCALE
	_photo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_photo_frame.add_child(_photo)
	_text = UiKit.rich_text(_paper, "", Vector2(12, 8), Vector2(468, 176), 16, UiKit.INK, true, true)
	_stamp = Label.new()
	_stamp.visible = false
	_stamp.add_theme_font_size_override("font_size", 44)
	_stamp.rotation_degrees = -12.0
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.add_child(_stamp)
	select(0, false)

func select(index: int, with_sound: bool = true) -> void:
	_selected = clampi(index, 0, 3)
	for i in _tab_buttons.size():
		UiKit.style_button(_tab_buttons[i], Color("#705a44") if i == _selected else Color("#373230"), 13)
	_refresh_paper()
	if with_sound:
		AudioDirector.play_sfx("paper", randf_range(0.9, 1.1))
	document_selected.emit(_selected)

func _refresh_paper() -> void:
	var is_rg := _selected == 0
	_photo_frame.visible = is_rg
	_text.position = Vector2(118, 8) if is_rg else Vector2(12, 8)
	_text.size = Vector2(364, 176) if is_rg else Vector2(468, 176)
	if is_rg:
		var atlas := AtlasTexture.new()
		atlas.atlas = load("res://assets/sprites/bust/%s.png" % str(_customer.get("rg", {}).get("photo_look", "student_0"))) as Texture2D
		atlas.region = Rect2(210, 20, 180, 240)
		_photo.texture = atlas
	_text.text = document_text(_selected)

func document_text(index: int) -> String:
	var rg: Dictionary = _customer.get("rg", {})
	var card: Dictionary = _customer.get("card", {})
	var book: Dictionary = _customer.get("book", {})
	match index:
		0:
			return "[b]REPÚBLICA FEDERATIVA DO BRASIL[/b]\n[b]Carteira de Identidade[/b]\n\n[b]Nome:[/b] %s\n[b]CPF:[/b] %s\n[b]Nascimento:[/b] %s\n[b]Emissão:[/b] %s\n[b]Assinatura:[/b] %s" % [rg.get("name", "—"), rg.get("cpf", "—"), rg.get("birth", "—"), rg.get("issue", "—"), rg.get("signature", "—")]
		1:
			return "[b]UNIFOR • CARTÃO DE MATRÍCULA[/b]\n\n[b]Titular:[/b] %s\n[b]Matrícula:[/b] %s\n[b]Curso:[/b] %s\n[b]Situação:[/b] %s\n[b]Período:[/b] %s" % [card.get("name", "—"), card.get("matricula", "—"), card.get("course", "—"), card.get("status", "—"), card.get("semester", "—")]
		2:
			return "[b]FICHA DO EXEMPLAR[/b]\n\n[b]Obra:[/b] %s\n[b]Autor:[/b] %s\n[b]ISBN:[/b] %s\n[b]Código:[/b] %s\n[b]ABNT:[/b] %s\n[b]Condição:[/b] %s" % [book.get("title", "—"), book.get("author", "—"), book.get("isbn", "—"), book.get("barcode", "—"), book.get("abnt", "—"), book.get("condition", "—")]
		_:
			return "[b]OBSERVAÇÃO DO BALCÃO[/b]\n\n%s\n\n[i]Compare postura, olhos, sombra, pés e sons com a iluminação da biblioteca. Documentos válidos não descartam uma presença anormal.[/i]" % str(_customer.get("clue", "Nenhuma anomalia aparente."))

## Carimba o papel visível (feedback visual da decisão).
func apply_stamp(approved: bool) -> void:
	_stamp.text = "APROVADO" if approved else "REJEITADO"
	_stamp.add_theme_color_override("font_color", Color("#2f7a3a") if approved else Color("#a8312a"))
	_stamp.position = Vector2(150, 70)
	_stamp.pivot_offset = Vector2(110, 25)
	_stamp.visible = true
	_stamp.scale = Vector2(2.4, 2.4)
	_stamp.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_stamp, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_stamp, "modulate:a", 0.9, 0.1)
