class_name DecisionPanel
extends Control
## Carimbos APROVADO / REJEITADO.

signal approved
signal rejected

var _approve_button: Button
var _reject_button: Button

func _init() -> void:
	position = Vector2(1066, 716)
	size = Vector2(450, 134)

func _ready() -> void:
	UiKit.panel(self, Vector2.ZERO, size, Color(0.13, 0.075, 0.055, 0.94), Color("#876343"), 8)
	UiKit.label(self, "DECISÃO DO BIBLIOTECÁRIO", Vector2(0, 8), Vector2(450, 24), 14, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_approve_button = UiKit.button(self, "APROVADO\n[%s]" % GameSettings.action_key_text("approve"), Vector2(20, 38), Vector2(200, 84), _emit_approved, UiKit.GREEN, 20)
	_reject_button = UiKit.button(self, "REJEITADO\n[%s]" % GameSettings.action_key_text("reject"), Vector2(230, 38), Vector2(200, 84), _emit_rejected, UiKit.RED, 20)

func set_enabled(enabled: bool) -> void:
	_approve_button.disabled = not enabled
	_reject_button.disabled = not enabled

func _emit_approved() -> void:
	approved.emit()

func _emit_rejected() -> void:
	rejected.emit()
