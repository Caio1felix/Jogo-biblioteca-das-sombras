extends Node
## Autoload "GameSettings": preferências do jogador (teclas, zoom, volumes, legendas) com persistência.

signal zoom_changed(value: float)
signal volumes_changed

const CONFIG_PATH := "user://settings.cfg"
const MIN_ZOOM := 1.0
const MAX_ZOOM := 1.5
const ZOOM_STEP := 0.1
const DEFAULT_KEYS := {"approve": KEY_A, "reject": KEY_R, "computer": KEY_E, "next": KEY_SPACE}
const ACTION_LABELS := {"approve": "Carimbar APROVADO", "reject": "Carimbar REJEITADO", "computer": "Abrir computador", "next": "Avançar / confirmar"}
const ACTIONS := ["approve", "reject", "computer", "next"]

var captions_enabled: bool = true
var flicker_enabled: bool = true
var view_zoom: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 0.9
var ambience_volume: float = 0.6

func _ready() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		_set_key(action_name, DEFAULT_KEYS[action_name])
	load_settings()

func _set_key(action_name: String, keycode: int) -> void:
	InputMap.action_erase_events(action_name)
	var ev := InputEventKey.new()
	ev.keycode = keycode as Key
	InputMap.action_add_event(action_name, ev)

func rebind(action_name: String, keycode: int) -> void:
	_set_key(action_name, keycode)
	save_settings()

func action_key_text(action_name: String) -> String:
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey:
			return (ev as InputEventKey).as_text_keycode()
	return "SEM TECLA"

func action_keycode(action_name: String) -> int:
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey:
			return (ev as InputEventKey).keycode
	return KEY_NONE

func set_zoom(value: float) -> void:
	view_zoom = clampf(snappedf(value, ZOOM_STEP), MIN_ZOOM, MAX_ZOOM)
	zoom_changed.emit(view_zoom)
	save_settings()

func zoom_in() -> void:
	set_zoom(view_zoom + ZOOM_STEP)

func zoom_out() -> void:
	set_zoom(view_zoom - ZOOM_STEP)

func set_volume(kind: String, value: float) -> void:
	value = clampf(value, 0.0, 1.0)
	match kind:
		"music": music_volume = value
		"sfx": sfx_volume = value
		"ambience": ambience_volume = value
	volumes_changed.emit()
	save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("view", "zoom", view_zoom)
	cfg.set_value("view", "captions", captions_enabled)
	cfg.set_value("view", "flicker", flicker_enabled)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "ambience", ambience_volume)
	for action_name in ACTIONS:
		cfg.set_value("keys", action_name, action_keycode(action_name))
	cfg.save(CONFIG_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	view_zoom = clampf(float(cfg.get_value("view", "zoom", 1.0)), MIN_ZOOM, MAX_ZOOM)
	captions_enabled = bool(cfg.get_value("view", "captions", true))
	flicker_enabled = bool(cfg.get_value("view", "flicker", true))
	music_volume = float(cfg.get_value("audio", "music", 0.8))
	sfx_volume = float(cfg.get_value("audio", "sfx", 0.9))
	ambience_volume = float(cfg.get_value("audio", "ambience", 0.6))
	for action_name in ACTIONS:
		var code := int(cfg.get_value("keys", action_name, DEFAULT_KEYS[action_name]))
		if code != KEY_NONE:
			_set_key(action_name, code)
