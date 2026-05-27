extends Node

@export var catalog: AudioCatalog

const MAX_POOL_SIZE := 24
const THROTTLE_TIME_MS := 45.0

var sfx_pool: Array[AudioStreamPlayer] = []
var active_sfx_players: Array[AudioStreamPlayer] = []

var bgm_players: Array[AudioStreamPlayer] = []
var current_bgm_index := 0

# Dictionary to track last play time per sound effect to prevent ears-blasting (clipping)
# Key: AudioStream path/hash, Value: system time in milliseconds
var sfx_throttle_map: Dictionary = {}

func _ready() -> void:
	# Initialize two BGM players for cross-fading
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.bus = &"Music"
		p.process_mode = PROCESS_MODE_ALWAYS
		add_child(p)
		bgm_players.append(p)
	
	# Pre-fill SFX pool with some players
	for i in range(8):
		_add_new_sfx_player_to_pool()

func _add_new_sfx_player_to_pool() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.process_mode = PROCESS_MODE_ALWAYS
	add_child(p)
	sfx_pool.append(p)
	p.finished.connect(func(): _on_sfx_finished(p))
	return p

func _on_sfx_finished(player: AudioStreamPlayer) -> void:
	if player in active_sfx_players:
		active_sfx_players.erase(player)
	if not player in sfx_pool:
		sfx_pool.append(player)

func play_sfx(stream: AudioStream, pitch_scale_range := Vector2(0.9, 1.1)) -> void:
	if stream == null:
		return
		
	# Prevent sound-clipping throttle check
	var stream_path := stream.resource_path
	var now := Time.get_ticks_msec()
	if sfx_throttle_map.has(stream_path):
		var diff: int = now - int(sfx_throttle_map[stream_path])
		if diff < THROTTLE_TIME_MS:
			return # Throttled, skip playing this frame
	
	sfx_throttle_map[stream_path] = now
	
	# Find an idle player
	var player: AudioStreamPlayer = null
	for p in sfx_pool:
		if not p.playing:
			player = p
			break
			
	if player == null:
		if sfx_pool.size() + active_sfx_players.size() < MAX_POOL_SIZE:
			player = _add_new_sfx_player_to_pool()
		else:
			# Steal the oldest active player
			if active_sfx_players.size() > 0:
				player = active_sfx_players.pop_front()
				player.stop()
			else:
				# Fallback to create one anyway
				player = _add_new_sfx_player_to_pool()
	
	sfx_pool.erase(player)
	active_sfx_players.append(player)
	
	player.stream = stream
	player.pitch_scale = randf_range(pitch_scale_range.x, pitch_scale_range.y)
	player.play()

func play_bgm(stream: AudioStream, fade_time := 1.0) -> void:
	if stream == null:
		return
		
	var current_player := bgm_players[current_bgm_index]
	var next_bgm_index := (current_bgm_index + 1) % 2
	var next_player := bgm_players[next_bgm_index]
	
	# If the same BGM is already playing on the current player, do nothing
	if current_player.playing and current_player.stream == stream:
		return
		
	current_bgm_index = next_bgm_index
	
	# Prepare next player
	next_player.stream = stream
	next_player.volume_db = -80.0
	next_player.play()
	
	# Tween crossfade
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	# Fade out current
	if current_player.playing:
		tween.tween_property(current_player, "volume_db", -80.0, fade_time)
		# Chain a stop to execute after the tween completes
		tween.chain().tween_callback(current_player.stop)
	
	# Fade in next
	tween.tween_property(next_player, "volume_db", 0.0, fade_time)

func stop_bgm(fade_time := 1.0) -> void:
	var current_player := bgm_players[current_bgm_index]
	if not current_player.playing:
		return
		
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(current_player, "volume_db", -80.0, fade_time)
	tween.tween_callback(current_player.stop)

# ── Catalog convenience ──

func play_sfx_catalog(entry: AudioStream, pitch_range := Vector2(0.9, 1.1)) -> void:
	play_sfx(entry, pitch_range)

func play_bgm_catalog(entry: AudioStream, fade_time := 1.0) -> void:
	play_bgm(entry, fade_time)
