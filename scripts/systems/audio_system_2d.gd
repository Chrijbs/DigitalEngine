class_name AudioSystem2D
extends Node

var catalog: Resource
var sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer


func configure(p_catalog: Resource) -> void:
	catalog = p_catalog
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = &"SFX"
	add_child(sfx_player)
	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music"
	add_child(music_player)
	if catalog != null and catalog.music_run != null:
		music_player.stream = catalog.music_run
		music_player.play()


func play_collect() -> void:
	_play(catalog.sfx_collect if catalog else null)


func play_hit() -> void:
	_play(catalog.sfx_hit if catalog else null)


func play_burst() -> void:
	_play(catalog.sfx_burst if catalog else null)


func play_snap() -> void:
	_play(catalog.sfx_snap if catalog else null)


func play_graze() -> void:
	_play(catalog.sfx_graze if catalog else null)


func play_upgrade() -> void:
	_play(catalog.sfx_upgrade if catalog else null)


func play_ui_confirm() -> void:
	_play(catalog.sfx_ui_confirm if catalog else null)


func play_ui_back() -> void:
	_play(catalog.sfx_ui_back if catalog else null)


func _play(stream: AudioStream) -> void:
	if stream == null or sfx_player == null:
		return
	sfx_player.stream = stream
	sfx_player.play()
