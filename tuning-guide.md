# 游戏数值调校指南（策划用）

本指南按当前项目结构维护。策划调数优先改 `data/` 下的 `.tres` 资源，不要直接改脚本。

## 基本规则

1. 用 Godot 编辑器打开 `.tres`，在 Inspector 里修改字段。
2. 修改后 `Ctrl+S` 保存，重新运行游戏即可看到效果。
3. 一次只改一类数值，记录原值，方便回退。
4. 不要改 `subtype`、`scene`、节点名和脚本路径，除非程序确认。
5. 当前主入口是 `res://scenes/ui/meta/title_screen.tscn`，玩法场景是 `res://scenes/main.tscn`。

## 目录速查

```text
data/
  config/       全局机制参数
  enemies/      敌人数据，配合 scenes/entities/*.tscn 使用
  waves/        普通波次和特殊攻击阵型
  boss/         Boss 弹幕/激光模式资源
  run_buffs/    Evolution 三选一池中的局内 Buff
  modules/      局外模块/技能相关数据
```

## 全局配置

| 文件 | 用途 |
|---|---|
| `data/config/run_balance.tres` | 核心平衡：世界速度、得分、擦弹、过载阈值、时间碎片收益、连击窗口、玩法区域 |
| `data/config/time_config.tres` | 时间控制手感：初始时间、时间上限、加速/减速输入、计时倍率 |
| `data/config/damage_config.tres` | 受伤、无敌、濒死救援、过载扣血 |
| `data/config/graze_energy_config.tres` | 擦弹能量、连击衰减、Boss 擦弹伤害 |
| `data/config/time_snap_burst_config.tres` | Time Snap / Time Burst 的持续、冷却、能量消耗 |
| `data/config/spawn_config.tres` | 普通刷怪节奏和难度成长 |
| `data/config/boss_balance_config.tres` | Boss 血量、激光厚度、随从尺寸/速度等 |
| `data/config/death_wall_config.tres` | 死亡墙推进、后退、接触伤害 |
| `data/config/coin_config.tres` | 金币价值、磁吸、金币阵型 |
| `data/config/fever_config.tres` | Fever 入口、退出、最低持续时间、倍率 |
| `data/config/fx_config.tres` | 屏幕震动、冲击波、过载压迫、Time Snap 视觉衰减 |
| `data/config/boost_catapult_config.tres` | 弹射门和弹射奖励 |

## 重要机制调校

### 过载扣血

过载扣血现在由 `damage_config.tres` 控制：

| 字段 | 说明 |
|---|---|
| `overdrive_damage_interval` | `fast_overdrive_time` 每跨过多少秒扣一次血，默认 1.0 |
| `overdrive_damage_amount` | 每次扣多少 lives，默认 1 |
| `invulnerable_duration` | 扣血后无敌帧时长 |
| `near_death_grace_duration` | 扣到 0 命后进入濒死救援的时长 |

注意：旧版的 `run_balance.fast_overdrive_damage_per_second` 时间惩罚已经不再作为主惩罚使用。当前过载惩罚是扣 lives。

### Time Snap / Time Burst

改 `data/config/time_snap_burst_config.tres`：

| 字段 | 说明 |
|---|---|
| `time_snap_duration` | Time Snap 保持时间 |
| `time_snap_cooldown` | Time Snap 冷却 |
| `time_snap_energy_cost_ratio` | Time Snap 消耗当前最大能量的比例 |
| `time_burst_cooldown` | Time Burst 冷却 |

Time Burst 清除 Hazard 时会在每个 Hazard 的 `global_position` 播放爆炸粒子，并生成终极时间碎片。

### Boss 三阶段

内部 `stage` 从 0 开始，但体验上对应：

| 内部 stage | 体验阶段 | 当前行为 |
|---|---|---|
| 0 | Stage 1 | 保持弹幕类型，弹幕数量 x2 |
| 1 | Stage 2 | 只使用上下两条移动激光带，有碰撞伤害 |
| 2 | Stage 3 | 激光带 + 弹幕 + 每 4 秒 1-2 个右侧随机增援 |

Boss 激光厚度改 `data/config/boss_balance_config.tres` 的 `laser_thickness`。弹幕模式改 `data/boss/boss_patterns_stage0.tres`、`stage1.tres`、`stage2.tres`。

### Evolution 局内 Buff

`data/run_buffs/` 下所有 `.tres` 会自动进入 Evolution 三选一池。当前包含普通数值 Buff 和 5 个风格化 Buff：

| 文件 | 效果 |
|---|---|
| `overdrive_mastery.tres` | 过载状态得分 x3，过载扣血间隔 x0.7 |
| `slow_specialist.tres` | Slow 擦弹能量 x1.5，Fast 得分倍率 -0.5 |
| `combo_frenzy.tres` | Fever 入口改为 8 combo，最低持续时间改为 1.5 秒 |
| `shard_recovery_optimization.tres` | 时间碎片可在 Fast/Normal 收集，基础收益改为 1.0 秒，最低仍 0.5 秒 |
| `charge_command.tres` | rusher/missile 碰撞伤害减半，移动速度 x2 |

新增 Buff 时优先复用 `scripts/data/run_buff_data.gd` 已有字段。没有字段表达的新机制需要程序扩展。

## 敌人数据

每种敌人有一个 `data/enemies/*.tres`，通常会指向一个 `scenes/entities/*.tscn`。

| 文件 | 说明 |
|---|---|
| `grunt.tres` | 普通敌人 |
| `blocker.tres` | 阻挡/追踪类敌人 |
| `rusher.tres` | 冲刺敌人 |
| `anchor.tres` | 不受时间变速影响的敌人 |
| `unstable.tres` | 爆炸敌人 |
| `sinewave.tres` | 正弦移动敌人 |
| `missile.tres` | 追踪、锁定、冲刺导弹 |
| `gravity_hole.tres` | 引力洞 |
| `mirror_grunt.tres` | 镜像敌人，已使用独立 `mirror_grunt.tscn` |
| `meteor.tres` | 斜向陨石 |
| `back_tracker.tres` | 后方追踪弹，5 秒自毁 |
| `laser_sweep.tres` | 局部激光扫射 |

常调字段：

| 字段 | 说明 |
|---|---|
| `base_size` | 碰撞体基础尺寸 |
| `base_speed_factor` | 速度倍率 |
| `score_reward` | 击破/通过奖励 |
| `rush_delay`、`rush_speed` | rusher 行为 |
| `track_vertical_speed`、`track_activation_threshold` | 追踪行为 |
| `missile_track_duration`、`missile_lock_duration`、`missile_rush_speed` | missile 行为 |
| `mirror_track_speed` | mirror_grunt 镜像追踪速度 |

## 波次与特殊攻击

普通波次在 `data/waves/*.tres`，每个 `WaveData` 里有多个 `WaveSpawnElement`。

`WaveSpawnElement.kind` 当前支持：

| kind | 用途 |
|---|---|
| `hazard` | 普通敌人，使用 `subtype` 指定敌人类型 |
| `time_shard` | 时间碎片 |
| `boost_gate` | 弹射门 |
| `meteor` | 斜向陨石 |
| `back_tracker` | 后方追踪弹 |
| `laser_sweep` | 局部激光扫射 |
| `mirror_enemy` | 镜像敌人 |

示例波次：`data/waves/wave_14_special_attacks.tres`。

## 常见目标

| 目标 | 修改位置 |
|---|---|
| 游戏整体变难 | `spawn_config.tres` 的刷怪间隔/难度成长，或敌人的 `base_speed_factor` |
| 过载更危险 | `damage_config.tres` 的 `overdrive_damage_interval` / `overdrive_damage_amount` |
| 玩家更耐打 | `damage_config.tres` 的 `invulnerable_duration`、玩家生命相关资源 |
| 擦弹给更多能量 | `graze_energy_config.tres` 的 `energy_gain_*` |
| Time Snap 更频繁 | `time_snap_burst_config.tres` 的 `time_snap_cooldown` 或能量消耗比例 |
| Boss 激光更宽 | `boss_balance_config.tres` 的 `laser_thickness` |
| Fever 更容易进入 | `fever_config.tres` 的 `fever_enter_combo_stacks`，或使用/调整 `combo_frenzy.tres` |
| 增加新波次 | 新建 `data/waves/*.tres`，复用现有 `WaveSpawnElement.kind` |

## 不建议策划直接改的内容

- `scripts/` 下的 GDScript。
- `.tscn` 场景结构、节点名称、脚本引用。
- `project.godot` 的 autoload、输入、渲染、主场景设置。

最后更新：2026-05
