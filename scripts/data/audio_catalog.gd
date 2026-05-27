class_name AudioCatalog
extends Resource

@export_multiline var description := ""

@export_group("背景音乐")
@export var title_bgm: AudioStream
@export var gameplay_bgm: AudioStream
@export var boss_bgm: AudioStream
@export var fever_bgm: AudioStream

@export_group("UI 音效")
@export var ui_confirm: AudioStream
@export var ui_cancel: AudioStream
@export var ui_hover: AudioStream

@export_group("游戏音效")
@export var sfx_hit: AudioStream
@export var sfx_graze: AudioStream
@export var sfx_collect_coin: AudioStream
@export var sfx_collect_shard: AudioStream
@export var sfx_time_snap: AudioStream
@export var sfx_time_burst: AudioStream
@export var sfx_boost_gate: AudioStream
@export var sfx_evolution: AudioStream
@export var sfx_near_death: AudioStream
@export var sfx_game_over: AudioStream