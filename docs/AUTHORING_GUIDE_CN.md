# DigitalEngine2D 内容编辑指南

本文档说明当前项目架构，以及策划、美术、音频和 UI 如何调整内容。项目原则是：场景负责结构和视觉，脚本负责状态同步，数值和内容放 Resource。

## 运行入口

- 标题界面：`res://scenes/ui/title_screen_2d.tscn`
- 局内主场景：`res://scenes/main/main_2d.tscn`
- 主配置：`res://data/config/game_config_2d.tres`
- 内容目录：`res://data/content/content_catalog_2d.tres`

## 核心架构

- `GameRoot2D`：只负责场景启动、系统引用注入、重开和返回标题。
- `RunLoop2D`：局内 tick coordinator，按顺序协调输入、时间、奖励、生成、实体、交互。
- `RunState2D`：局内阶段、剩余时间、暂停、结束状态。
- `InputController2D`：W/S、鼠标加减速、Q/E、暂停、Cheat Panel 输入。
- `TimeModeController2D`：左键加速、右键减速、Time Snap、Burst 冷却。
- `TimeSkillSystem2D`：Time Snap / Burst 的消耗、冷却、清场触发。
- `RewardSystem2D`：分数、金币、combo、Fever、能量、Backlash。
- `SpawnSystem2D`：生成计时、金币/时间碎片自然生成。
- `WaveScheduler2D`：波次 min_time、weight、反重复选择。
- `SpawnRequestBuilder2D`：把 WaveData 转换成实际生成请求。
- `SpawnFactory2D`：只从 `ContentCatalog2D` 实例化实体。
- `InteractionSystem2D`：碰撞、受伤、擦弹、收集、磁吸、Gravity Hole、Burst 掉落。
- `HudPresenter2D`：把局内状态映射到 HUD，不计算玩法。
- `AudioSystem2D` / `FeedbackSystem2D`：音效与事件型视觉反馈。
- `ScreenEffects2D`：全屏 shader、像素化、Time Snap 冻结、Backlash 暗角、屏幕震动。

## UI 编辑

所有基础 UI 都是可手动调整的 Godot 场景：

- 标题：`res://scenes/ui/title_screen_2d.tscn`
- HUD：`res://scenes/ui/hud_2d.tscn`
- 暂停界面：内置在 `res://scenes/ui/hud_2d.tscn`
- 结算：`res://scenes/ui/run_summary_2d.tscn`
- 局外准备与构筑选择：`res://scenes/ui/preparation_screen_2d.tscn`
- Cheat Panel：`res://scenes/ui/cheat_panel_2d.tscn`

UI 脚本只通过导出的 `NodePath` 找节点。美术可以调整布局、Margin、颜色、字号、StyleBox、按钮尺寸；如果改了关键节点位置，需要在 Inspector 里同步更新对应脚本的 NodePath。

构筑展示页不会运行时创建 UI 节点。它使用场景里预放的 `ProfileCard0` 到 `ProfileCard4`，脚本只把 `ContentCatalog2D.build_profiles` 的文字填进去。要改卡片样式，直接改这些卡片节点。

## 策划如何调数值

主数值在：

- `res://data/config/game_config_2d.tres`

常调字段：

- 玩家：`player_home_x`、`player_move_speed`、`player_collision_size`
- 时间模式：`fast_world_scale`、`slow_world_scale`、`fast_timer_rate`、`slow_timer_rate`
- Time Snap / Burst：`time_snap_duration`、`time_snap_cooldown`、`time_burst_cooldown`
- Combo / Fever：`combo_window_seconds`、`max_combo_stacks`、`fever_enter_combo_stacks`
- 生成节奏：`wave_gap_min`、`wave_gap_max`、`time_shard_interval`、`coin_interval`
- 磁吸：`coin_magnet_range`、`time_shard_magnet_range`

拾取生成细节在：

- `res://data/config/pickup_spawn_default.tres`

可调：

- TimeShard 第一次出现时间
- TimeShard 出生 X 偏移和边缘随机
- Coin pattern 的初始速度、列数
- Burst shard 掉落偏移

波次在：

- `res://data/waves/`

新增或移除波次后，需要在：

- `res://data/content/content_catalog_2d.tres`

里维护 `waves` 数组。

## 美术如何换资源

实体数据在：

- 敌人：`res://data/enemies/`
- 拾取物：`res://data/pickups/`

常调字段：

- `texture`：贴图
- `visual_size`：视觉尺寸
- `tint`：颜色
- `collision`：碰撞尺寸 Resource
- `movement`：移动行为 Resource
- `spawn_mode` / `spawn_x_offset` / `spawn_y_offset`：特殊生成方式

通用反馈颜色和 fallback 视觉在：

- `res://data/config/feedback_visual_default.tres`

可调：

- 背景颜色、Playfield 边框
- 加速/减速 overlay
- 玩家火焰、慢速指示圈
- 金币、时间碎片、BoostGate fallback 颜色
- missile warning 颜色
- hit / Snap / Burst / Fever 闪屏参数

屏幕后处理场景在：

- `res://scenes/ui/screen_effects_2d.tscn`

它包含三层可替换的 `ColorRect + ShaderMaterial`：

- `PixelizeLayer`：默认使用 `res://scenes/ui/orthographic_pixelize.gdshader`，负责整体像素化、色阶、抖动、边缘压暗。
- `SnapLayer`：默认使用 `res://scenes/ui/time_snap_freeze.gdshader`，Time Snap 时短暂冷色冻结。
- `BacklashLayer`：默认使用 `res://scenes/ui/backlash_vignette.gdshader`，长时间加速惩罚时红色暗角。

屏幕震动由主场景里的 `ScreenCamera` 和 `ScreenEffects2D` 负责。美术和手感调整优先改 `feedback_visual_default.tres`：

- `pixelize_enabled` / `pixelize_amount`
- `pixel_virtual_resolution`
- `pixel_grid_strength`
- `pixel_posterize_strength`
- `pixel_color_steps`
- `hit_shake_duration` / `hit_shake_amplitude`
- `burst_shake_duration` / `burst_shake_amplitude`
- `snap_shake_duration` / `snap_shake_amplitude`
- `overdrive_shake_amplitude`
- `hit_stop_duration`
- `burst_hit_stop_duration`

如果希望 HUD 保持清晰，可以把 `screen_effects_2d.tscn` 的 `CanvasLayer.layer` 调低到 HUD 以下；当前默认会像素化包含 HUD 在内的整屏画面。

## 音频如何替换

音频目录在：

- `res://data/content/audio_catalog_2d.tres`

字段包括：

- `sfx_collect`
- `sfx_hit`
- `sfx_burst`
- `sfx_snap`
- `sfx_graze`
- `sfx_boss`
- `music_run`

玩法脚本不会直接写音频路径。替换音频时只改 AudioCatalog。

## 当前刻意保留为接口的部分

以下只保留接口，不在当前阶段展开完整玩法：

- Boss：`BossSystem2D`、`BossData2D`、`BossPatternData2D`
- 局外成长：`ProgressionRepository2D`、`build_profiles`、模块/角色变体 catalog 槽位
- 教程：数据字段已保留，但暂不实现流程

## 修改后验证

主场景：

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine2D --headless --quit-after 120 res://scenes/main/main_2d.tscn
```

项目入口：

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine2D --headless --quit-after 10
```
