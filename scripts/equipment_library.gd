class_name EquipmentLibrary
extends RefCounted


static func all_items() -> Array:
	return [
		{
			"id": "engine",
			"name": "超载引擎",
			"desc": "高速得分提高，崩塌墙后退更快。",
		},
		{
			"id": "phase",
			"name": "相位核心",
			"desc": "减速擦边充能提高，擦边窗口更宽。",
		},
		{
			"id": "capacitor",
			"name": "时间电容",
			"desc": "时间碎片恢复更多时间，时间爆发容量提高。",
		},
		{
			"id": "brake",
			"name": "陶瓷刹车",
			"desc": "急停漂移更短，减速计时惩罚降低。",
		},
		{
			"id": "chain",
			"name": "连锁棱镜",
			"desc": "不稳定体爆炸范围更大，连锁得分更高。",
		},
		{
			"id": "armor",
			"name": "热防护层",
			"desc": "高速过载更晚开始，碰撞惩罚降低。",
		},
		{
			"id": "collector",
			"name": "低速收束器",
			"desc": "减速时的时间碎片吸附范围提高。",
		},
	]
