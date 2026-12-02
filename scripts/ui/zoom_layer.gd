class_name ZoomLayer
extends Control
## Camada que amplia cenário + visitante (1.0–1.5×) sem afetar HUD, documentos e decisão.

func _init() -> void:
	size = Vector2(1536, 864)
	pivot_offset = Vector2(768, 432)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	apply_zoom(GameSettings.view_zoom)
	GameSettings.zoom_changed.connect(apply_zoom)

func apply_zoom(value: float) -> void:
	scale = Vector2.ONE * value
