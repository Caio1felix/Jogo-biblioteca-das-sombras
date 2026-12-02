extends Node
## Autoload "AudioDirector": música de suspense em loop, ambiência da biblioteca e efeitos sonoros.

const MUSIC_PATH := "res://assets/audio/music_suspense.ogg"
const AMBIENCE_PATH := "res://assets/audio/ambience.ogg"
const SFX := {
	"stamp": "res://assets/audio/stamp.wav",
	"bell": "res://assets/audio/bell.wav",
	"sting": "res://assets/audio/sting.wav",
	"paper": "res://assets/audio/paper.wav",
	"click": "res://assets/audio/click.wav",
}
const MUSIC_BASE_DB := -7.0
const AMBIENCE_BASE_DB := -16.0

var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _sfx_players: Dictionary = {}
var _duck_tween: Tween
var _duck_db: float = 0.0

func _ready() -> void:
	_music = _make_loop_player("Musica", MUSIC_PATH)
	_ambience = _make_loop_player("Ambiencia", AMBIENCE_PATH)
	for key in SFX.keys():
		var stream := load(SFX[key]) as AudioStream
		if stream == null:
			continue
		var player := AudioStreamPlayer.new()
		player.name = "Sfx_" + str(key)
		player.stream = stream
		add_child(player)
		_sfx_players[key] = player
	GameSettings.volumes_changed.connect(apply_volumes)
	apply_volumes()

func _make_loop_player(player_name: String, path: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	var stream := load(path) as AudioStream
	if stream != null:
		_enable_loop(stream)
		player.stream = stream
	add_child(player)
	return player

func _enable_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		var bytes_per_frame := (2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1) * (2 if wav.stereo else 1)
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.data.size() / bytes_per_frame)

func start_all() -> void:
	if _music.stream != null and not _music.playing:
		_music.play()
	if _ambience.stream != null and not _ambience.playing:
		_ambience.play()

func apply_volumes() -> void:
	_music.volume_db = MUSIC_BASE_DB + _duck_db + _to_db(GameSettings.music_volume)
	_ambience.volume_db = AMBIENCE_BASE_DB + _to_db(GameSettings.ambience_volume)

func _to_db(linear: float) -> float:
	return -80.0 if linear <= 0.001 else linear_to_db(linear)

## Abaixa a música (ex.: ao abrir o terminal) para dar destaque à interface.
func duck(amount_db: float, duration: float = 0.4) -> void:
	if _duck_tween != null and _duck_tween.is_running():
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_method(_set_duck, _duck_db, amount_db, duration)

func _set_duck(value: float) -> void:
	_duck_db = value
	apply_volumes()

func play_sfx(sfx_name: String, pitch: float = 1.0, offset_db: float = 0.0) -> void:
	var player = _sfx_players.get(sfx_name)
	if player == null:
		return
	player.pitch_scale = pitch
	player.volume_db = offset_db + _to_db(GameSettings.sfx_volume)
	player.play()
