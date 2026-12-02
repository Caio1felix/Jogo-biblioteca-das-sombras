class_name GameScreen
extends Control
## Classe base de todas as telas: ocupa a viewport 1536×864 e oferece backdrop/vinheta.

const VIEW_SIZE := Vector2(1536, 864)
const POV_TEXTURE: Texture2D = preload("res://assets/library_pov.png")

func _init() -> void:
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS

func add_backdrop(texture: Texture2D, darken: float = 0.5) -> void:
	var bg := TextureRect.new()
	bg.texture = texture
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = VIEW_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.018, 0.025, darken)
	shade.size = VIEW_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

func add_vignette(strength: float = 0.65) -> TextureRect:
	var v := TextureRect.new()
	v.texture = UiKit.make_vignette(strength)
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_SCALE
	v.size = VIEW_SIZE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	return v
