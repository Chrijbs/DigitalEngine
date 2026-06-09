# DigitalEngine 内容编辑指南

本文档面向策划、美术、UI 和调参工作。当前项目基准是 Godot 4.6 的新版 2D 路径：场景负责结构和视觉，脚本负责状态同步与运行逻辑，数值和内容放 Resource。

## 运行入口

- 标题界面：`res://scenes/ui/title_screen_2d.tscn`
- 局内主场景：`res://scenes/main/main_2d.tscn`
- 主配置：`res://data/config/game_config_2d.tres`
- 内容目录：`res://data/content/content_catalog_2d.tres`
- 当前主线：所有新版系统都走 `_2d` 场景和脚本；旧版非 `_2d` 文件只作为参考，不作为新功能基准。

## 核心架构

- `GameRoot2D`：场景启动、系统引用注入、重开、返回标题/准备页面。
- `RunLoop2D`：局内 tick coordinator，按顺序协调输入、时间、奖励、生成、实体、交互、回溯、教程、任务和结算。
- `RunState2D`：局内阶段、剩余时间、暂停、结束原因。
- `InputController2D`：W/S、鼠标加速/减速、E Snap、空格 Burst、R 慢速压力释放、暂停、Cheat Panel 输入。
- `TimeModeController2D`：左键加速、右键减速、过载/反噬、Snap/Burst 冷却。
- `TimeSkillSystem2D`：Time Snap / Burst 的消耗、冷却、清场和技能增强。
- `TimelineRewindSystem2D`：Fever 撞击后的时间回溯，包含敌人恢复和已拾取物清理。
- `RewardSystem2D`：分数、金币、combo、Fever、能量、结算统计、任务奖励。
- `SpawnSystem2D`：波次计时、金币/时间碎片/心的自然生成、Burst 金币窗口。
- `WaveScheduler2D`：波次 min_time、weight、教程过滤、Fever 过滤、反重复选择。
- `SpawnRequestBuilder2D`：把 `WaveData2D` 的基础元素、前后期元素和拾取物阵型转换成实际生成请求。
- `SpawnFactory2D`：只从 `ContentCatalog2D` 实例化实体。
- `InteractionSystem2D`：碰撞、受伤、擦边、收集、磁吸、Gravity Hole、Burst 掉落。
- `MissionSystem2D`：每个存档持有 3 个任务；任务完成后只刷新完成的那一个。
- `UpgradeSystem2D`：分数升级、技能树前置关系、升级选择。
- `TutorialSystem2D`：第一局教程、死亡墙/倒计时限制、无缝进入正式游戏。
- `HudPresenter2D`：把局内状态映射到 HUD，不计算玩法。
- `ProgressionRepository2D`：存档、金币钱包、历史最高分、飞船/技能树/永久加成/任务状态。
- `SettingsRepository2D`：音量和显示设置，标题设置和暂停设置共用。

## UI 编辑

所有基础 UI 都应是可手动调整的 Godot 场景：

- 标题：`res://scenes/ui/title_screen_2d.tscn`
- 存档选择：`res://scenes/ui/save_slot_screen_2d.tscn`
- 准备与构筑选择：`res://scenes/ui/preparation_screen_2d.tscn`
- 标题设置：`res://scenes/ui/settings_screen_2d.tscn`
- HUD：`res://scenes/ui/hud_2d.tscn`
- 暂停界面：内置在 `hud_2d.tscn`
- 暂停设置：内置在 `hud_2d.tscn`，复用 `SettingsRepository2D`
- 升级选择：`res://scenes/ui/upgrade_choice_2d.tscn`
- 结算：`res://scenes/ui/run_summary_2d.tscn`
- 教程覆盖层：`res://scenes/ui/tutorial_overlay_2d.tscn`
- Cheat Panel：`res://scenes/ui/cheat_panel_2d.tscn`

UI 脚本只做节点绑定、信号连接、动态文本刷新、可见性切换和页面跳转请求。布局、静态文字、颜色、字号、StyleBox、按钮尺寸、主题资源应优先留在场景或资源里。

如果需要改 HUD 风格，优先改：

- `res://scenes/ui/hud_2d.tscn`
- `res://scenes/ui/styles/`
- `res://assets/ui/`

如果改了关键节点路径，必须同步更新对应脚本里的节点引用，并做场景加载验证。

## 主配置怎么调

`game_config_2d.tres` 不直接承载所有数值，而是组合多个子配置：

- `run_balance_default.tres`：开局时间、最大时间、游戏区域、难度、升级分数阈值。
- `player_tuning_default.tres`：玩家速度、碰撞、慢速压力、转向/视觉手感。
- `time_mode_default.tres`：加速、减速、过载、反噬、Snap、Burst。
- `reward_default.tres`：分数、金币、combo、Fever、擦边、能量。
- `spawn_tuning_default.tres`：波次间隔和生成节奏。
- `pickup_spawn_default.tres`：金币、时间碎片、心、磁吸、Burst 金币窗口。
- `feedback_visual_default.tres`：屏幕震动、hit stop、闪屏、颜色、fallback 视觉。
- `world_background_default.tres`：背景层、UI 保留区域、辅助线、fallback 背景。
- `fever_rewind_default.tres`：Fever 撞击回溯的时间、速度曲线、惩罚。
- `death_wall_default.tres`：死亡墙推进、难度、伤害、视觉脉冲。
- `meta_progression_default.tres`：存档路径、技能槽位、商店折扣。
- `tutorial_default.tres`：教程步骤和限制。
- `mission_default.tres`：任务池和同时激活数量。

原则：新数值如果属于已有系统，放进对应子配置；如果是独立系统，新增独立 Resource schema 和配置资源，再接到 `GameConfig2D`。

## 波次怎么编辑

波次文件在：

- `res://data/waves/`

新增或移除波次后，在：

- `res://data/content/content_catalog_2d.tres`

维护 `waves` 数组。

`WaveData2D` 目前支持：

- `elements`：该波次始终生成的元素。
- `phase_switch_time`：前后期切换时间，单位秒。
- `early_elements`：生存时间小于 `phase_switch_time` 时追加。
- `late_elements`：生存时间达到 `phase_switch_time` 后追加。
- `coin_formation_elements`：金币阵型。
- `time_shard_formation_elements`：时间碎片阵型。
- `boost_gate_formation_elements`：加速门阵型。

每个元素使用 `WaveSpawnElement2D`：

- `entity_id`：要生成的敌人或拾取物 ID。
- `lane`：所在轨道。
- `delay`：相对本波开始的延迟。
- `x_offset` / `y_offset`：出生点偏移。
- `tags`：给后续筛选或调试使用。

设计原则：

- 敌人压力、金币阵型、时间碎片阵型、加速门阵型如果是“设计好的阵型”，放在 `WaveData2D`。
- 普通散落金币、心、周期性时间碎片由 `PickupSpawnConfig2D` 和 `SpawnSystem2D` 管。
- 后期难度变化优先用 `late_elements`、`min_time`、`weight` 和配置里的难度参数，不要在生成脚本里写一次性逻辑。

## 任务怎么编辑

任务资源在：

- `res://data/missions/`

任务池在：

- `res://data/config/mission_default.tres`

每个任务使用 `MissionData2D`：

- `id`：唯一 ID。
- `difficulty` / `difficulty_label`：难度等级和显示标签。
- `title` / `description`：暂停菜单展示文案。
- `progress_stat`：读取 `RewardSystem2D.run_stats` 的统计 key。
- `target_value`：目标值。
- `reward_coins`：完成奖励金币。

当前规则：

- 每个存档同时持有 3 个任务。
- 任务不会每局刷新。
- 完成一个任务后，奖励金币并只刷新这个任务。
- 暂停菜单显示当前任务进度。

新增任务前先确认 `RewardSystem2D` 是否已经记录对应统计；如果没有，先在合适事件里增加 run stat，不要让任务系统自己推断玩法事件。

## 技能、永久加成、飞船

飞船：

- 数据：`res://data/player/variants/`
- 视觉映射：`res://data/player/visuals/`
- 美术贴图/AtlasTexture：`res://assets/spritesheets/` 下按角色分类。

局内技能树：

- 技能树：`res://data/skill_trees/`
- 技能节点：`res://data/upgrades/`
- 结构：一级 -> 二级 A/B 分支 -> 三级。
- 升级触发：按分数增长，阈值来自 `run_balance_default.tres`。

永久加成：

- 资源：`res://data/permanent_upgrades/`
- 存档：`ProgressionRepository2D.permanent_upgrade_levels`
- 用途：只做基础属性的小幅长期提升，不应替代局内技能选择。

商店和准备页面只读/写 `ProgressionRepository2D`，不要直接修改局内系统状态。

## 美术如何换资源

实体数据在：

- 敌人：`res://data/enemies/`
- 拾取物：`res://data/pickups/`

常调字段：

- `texture`：贴图或 AtlasTexture。
- `visual_size`：视觉尺寸。
- `tint`：颜色。
- `collision`：碰撞 Resource。
- `movement`：移动行为 Resource。
- `spawn_mode` / `spawn_x_offset` / `spawn_y_offset`：特殊生成方式。

玩家 sprite-sheet 选择不应写死在玩家脚本里；优先通过 `PlayerVisualConfig2D` / AtlasTexture / SpriteFrames 资源配置，让同一逻辑能替换多架飞船。

原始 sprite sheet PNG 放在：

- `res://assets/spritesheets/_atlases/`

未分类临时文件可以先进：

- `res://assets/spritesheets/_incoming/`

角色、敌人、VFX 等实际引用资源按角色放到：

- `res://assets/spritesheets/player/`
- `res://assets/spritesheets/enemies/`
- `res://assets/spritesheets/projectiles/`
- `res://assets/spritesheets/pickups/`
- `res://assets/spritesheets/vfx/`
- `res://assets/spritesheets/ui/`

当前运行时资产索引在：

- `res://data/content/active_asset_manifest_2d.tres`

换主题或替换临时资产时，先从这个资源确认主要背景、实体、拾取物、VFX、UI、音频和原始素材根目录，再进入对应数据资源替换具体贴图、AtlasTexture、场景或样式。

## 视觉反馈和屏幕效果

通用反馈颜色和 fallback 视觉在：

- `res://data/config/feedback_visual_default.tres`

可调：

- 玩家火焰、Fever/Overdrive 颜色。
- hit / Snap / Burst / Fever 闪屏参数。
- hit stop 和屏幕震动。
- missile warning 颜色。
- fallback 拾取物/敌人颜色。

屏幕后处理场景在：

- `res://scenes/ui/screen_effects_2d.tscn`

它包含：

- `PixelizeLayer`：整体像素化、色阶、抖动、边缘处理。
- `SnapLayer`：Time Snap 冻结。
- `BacklashLayer`：长时间加速/减速惩罚暗角。

HUD 应保持在像素化层之上，避免 UI 文字被像素化影响可读性。

世界背景由：

- `WorldBackground2D`
- `res://data/config/world_background_default.tres`

负责。背景滚动使用逐帧积分，不要用 `survival_time * current_world_scale` 反推位置，否则加速/减速切换会跳变。

## 音频如何替换

音频目录在：

- `res://data/content/audio_catalog_2d.tres`

玩法脚本不应直接写音频路径。替换音效或音乐只改 AudioCatalog。

## 本地验证

主场景验证建议用临时 `HOME`，避免 Godot `user://` 写入真实存档：

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --quit-after 120 res://scenes/main/main_2d.tscn
rc=$?
rm -rf "$tmp_home"
exit $rc
```

平衡探针：

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --script tools/run_balance_probe.gd
rc=$?
rm -rf "$tmp_home"
exit $rc
```

探针会输出 1/3/5 分钟平均分、升级进度、死亡原因、金币收入、时间碎片收入和分数构成。它是调参参考，不等于真实玩家表现。
