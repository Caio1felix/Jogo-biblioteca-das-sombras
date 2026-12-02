class_name UiKit
extends RefCounted
## Fábrica de widgets estilizados (painéis, rótulos, botões) e paleta de cores do jogo.

const GOLD := Color("#d2a66c")
const CREAM := Color("#f0dfc4")
const TEXT := Color("#e5d5b7")
const MUTED := Color("#b9aa95")
const PANEL := Color(0.07, 0.065, 0.07, 0.95)
const BORDER := Color("#8a6a4c")
const PAPER := Color("#e8dcc0")
const INK := Color("#2c2119")
const GREEN := Color("#48634a")
const RED := Color("#874542")

static func panel(parent: Control, pos: Vector2, size: Vector2, color: Color = PANEL, border: Color = BORDER, radius: int = 8) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)
	return p

static func label(parent: Control, text_value: String, pos: Vector2, size: Vector2, font_size: int = 20, color: Color = TEXT, align: int = HORIZONTAL_ALIGNMENT_LEFT, valign: int = VERTICAL_ALIGNMENT_TOP) -> Label:
	var l := Label.new()
	l.text = text_value
	l.position = pos
	l.size = size
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align as HorizontalAlignment
	l.vertical_alignment = valign as VerticalAlignment
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

static func rich_text(parent: Control, text_value: String, pos: Vector2, size: Vector2, font_size: int = 18, color: Color = TEXT, bbcode: bool = false, scroll: bool = true) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = bbcode
	r.text = text_value
	r.position = pos
	r.size = size
	r.fit_content = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.scroll_active = scroll
	r.scroll_following = false
	r.clip_contents = true
	r.add_theme_font_size_override("normal_font_size", font_size)
	r.add_theme_font_size_override("bold_font_size", font_size)
	r.add_theme_color_override("default_color", color)
	r.add_theme_constant_override("line_separation", 5)
	r.mouse_filter = Control.MOUSE_FILTER_STOP if scroll else Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

static func button_style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style

static func style_button(b: Button, color: Color, font_size: int = 18) -> void:
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color("#f0e4ce"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("#8a8076"))
	b.add_theme_stylebox_override("normal", button_style(color, Color("#80684f")))
	b.add_theme_stylebox_override("hover", button_style(color.lightened(0.16), Color("#d1aa72")))
	b.add_theme_stylebox_override("pressed", button_style(color.darkened(0.20), Color("#d1aa72")))
	b.add_theme_stylebox_override("disabled", button_style(color.darkened(0.35), Color("#51443b")))

static func button(parent: Control, text_value: String, pos: Vector2, size: Vector2, callback: Callable, color: Color = Color("#3b3532"), font_size: int = 18) -> Button:
	var b := Button.new()
	b.text = text_value
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	style_button(b, color, font_size)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

## Textura radial para escurecer as bordas da tela (vinheta).
static func make_vignette(strength: float = 0.65) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.02, 0.0, 0.03, strength)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 144
	return tex
