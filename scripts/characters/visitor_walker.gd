class_name VisitorWalker
extends Node2D
## Visitante de corpo inteiro caminhando pelo mapa (spritesheet 3 quadros: passo A, parado, passo B).

const FRAME_H := 192.0
var moving: bool = true
var _sprite: Sprite2D
var _time: float = 0.0
var _look: String = ""

func setup(look_id: String) -> void:
	_look = look_id
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/walk/%s.png" % look_id) as Texture2D
	_sprite.hframes = 3
	_sprite.centered = true
	_sprite.offset = Vector2(0, -FRAME_H * 0.5)   # origem do nó = pés
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	scale = Vector2(0.5, 0.5)

func _process(delta: float) -> void:
	if _sprite == null:
		return
	_time += delta
	var cycle := [0, 1, 2, 1]
	_sprite.frame = cycle[int(_time * 7.0) % 4] if moving else 1
	var hop := 0.0
	if _look == "saci" and moving:
		hop = absf(sin(_time * 9.0)) * 16.0
	_sprite.offset = Vector2(0, -FRAME_H * 0.5 - hop)
	if _look == "boitata":
		_sprite.modulate = Color(1.0, 0.88 + 0.12 * sin(_time * 11.0), 0.85 + 0.15 * sin(_time * 7.0))
