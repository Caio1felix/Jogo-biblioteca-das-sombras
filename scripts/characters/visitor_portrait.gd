class_name VisitorPortrait
extends Sprite2D
## Busto ("half body") do visitante atrás do balcão, com entrada animada e respiração.

const SIZE := Vector2(600, 400)
var look: String = "student_0"
var _idle_tween: Tween

func setup(look_id: String) -> void:
	look = look_id
	texture = load("res://assets/sprites/bust/%s.png" % look_id) as Texture2D
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Desliza da direita até o balcão; ao terminar começa a respirar.
func enter_to(target: Vector2, animate: bool) -> void:
	if not animate:
		position = target
		_start_idle()
		return
	position = target + Vector2(420, 0)
	modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "position", target, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 1.0, 0.5)
	tw.chain().tween_callback(_start_idle)

func _start_idle() -> void:
	if _idle_tween != null and _idle_tween.is_running():
		_idle_tween.kill()
	var base_y := position.y
	_idle_tween = create_tween().set_loops()
	_idle_tween.tween_property(self, "position:y", base_y - 3.0, 1.9).set_trans(Tween.TRANS_SINE)
	_idle_tween.tween_property(self, "position:y", base_y, 1.9).set_trans(Tween.TRANS_SINE)
	if look == "boitata":
		var glow := create_tween().set_loops()
		glow.tween_property(self, "modulate", Color(1.12, 0.96, 0.9), 0.7)
		glow.tween_property(self, "modulate", Color.WHITE, 0.9)
