# 美术资源替换指南（美术用）

本指南按当前项目结构维护。美术替换资源优先打开 `.tscn` 场景，修改真实节点上的贴图、材质、粒子参数。

## 基本规则

1. 新图片、音效放到 `assets/` 下，Godot 会自动生成 `.import` 文件。
2. 不要删除、移动 `.import` 文件。
3. 不要用文本编辑器直接改 `.tscn` / `.tres`，用 Godot 编辑器改。
4. 不要改节点名、脚本、信号连接和场景结构，除非程序确认。
5. 敌人视觉以场景里的 `VisualRoot/Sprite2D` 为主，`EnemyData.texture` 只作为旧资源 fallback。

## 资源和场景目录

```text
assets/                         图片、音效、字体等原始资源
scenes/player.tscn              玩家飞船
scenes/entities/                敌人、道具、Boss、子弹、掉落物
scenes/effects/                 粒子特效
scenes/ui/                      HUD、菜单、弹窗、Evolution UI
themes/                         UI Theme 和 StyleBox
data/enemies/                   敌人数据，指向实体场景
data/run_buffs/                 Buff 数据和显示文案
```

## 替换敌人贴图

1. 打开对应敌人场景，例如 `scenes/entities/grunt.tscn`。
2. 在场景树中选中 `VisualRoot/Sprite2D`。
3. 在 Inspector 里把新图片拖到 `Texture`。
4. 需要调颜色时改 `Sprite2D.modulate`。
5. 需要调碰撞体时选中 `HitboxComponent/CollisionShape2D`，修改 Shape 尺寸。
6. `Ctrl+S` 保存。

当前常用实体场景：

| 场景 | 用途 |
|---|---|
| `grunt.tscn` | 普通敌人，也被部分特殊敌人复用 |
| `rusher.tscn` | 冲刺敌人 |
| `missile.tscn` | 导弹敌人 |
| `blocker.tscn` | 阻挡敌人 |
| `anchor.tscn` | 锚点敌人 |
| `unstable.tscn` | 爆炸敌人 |
| `sinewave.tscn` | 正弦敌人 |
| `gravity_hole.tscn` | 引力洞 |
| `mirror_grunt.tscn` | 镜像敌人，独立可替换 |
| `coin.tscn` | 金币 |
| `time_shard.tscn` | 时间碎片 |
| `boost_gate.tscn` | 弹射门 |
| `boss.tscn` | Boss 本体 |
| `boss_bullet.tscn` | Boss 子弹 |
| `loot_pickup.tscn` | Boss 掉落 |

新增的 `meteor`、`back_tracker`、`laser_sweep` 目前通过现有场景复用视觉：分别由 `data/enemies/meteor.tres`、`back_tracker.tres`、`laser_sweep.tres` 指向场景。若需要完全独立贴图槽，建议让程序新建对应 `.tscn`。

## 替换玩家飞船和加速火花

打开 `scenes/player.tscn`：

| 节点/分组 | 可改内容 |
|---|---|
| `Sprite2D` | 玩家飞船贴图 |
| Player 的 `Sprite Tints` 分组 | Normal/Fast/Slow 模式颜色 |
| Player 的 `Flame Colors` 分组 | 火焰颜色 |
| Player 的 `Fever Flame` 分组 | Fever 彩色火焰 |
| Player 的 `Flame Geometry` 分组 | 火焰长度、线条数量、粗细、脉冲 |
| `OverdriveSparkParticles` | 加速过载火花贴图、数量、生命周期、颜色/材质 |

火花逻辑由代码控制：按住加速且超过过载宽限后才发射；松开加速会停止；图层在玩家 Sprite 下方。美术只需要改 `OverdriveSparkParticles` 的视觉参数。

## 替换粒子特效

粒子场景在 `scenes/effects/`：

| 场景 | 用途 |
|---|---|
| `particles_explosion.tscn` | 爆炸、Time Burst 清敌、受击反馈 |
| `particles_collect.tscn` | 收集反馈 |
| `particles_graze.tscn` | 擦弹反馈 |

打开对应场景，选中粒子节点，常改字段：

- `texture`
- `amount`
- `lifetime`
- `one_shot`
- `emitting`
- `process_material`
- 颜色、速度、扩散、阻尼等粒子参数

## 替换 Time Snap 全屏视觉

Time Snap 全屏冷蓝 tint 使用：

- `scenes/ui/time_snap_freeze.gdshader`
- `scripts/gameplay/time_controller.gd` 中运行时创建的全屏 `ColorRect`

如果只是改色调或强度，可以请程序调整 shader 的 tint 参数或暴露成资源。不要直接把 shader 改成固定白色或不采样屏幕纹理，否则会导致全屏纯色。

## Boss 激光视觉

Boss 激光由 `BossController` 动态绘制。当前 `BossController` 由 `EvolutionManager` 运行时创建，不再是 `main.tscn` 里的静态节点。

可调视觉参数在 `scripts/gameplay/boss_controller.gd` 的导出字段中，但目前不是场景节点上的常驻 Inspector 配置。需要调整以下视觉项时，建议找程序暴露到资源或场景：

- `laser_warning_color`
- `laser_beam_outer_color`
- `laser_beam_core_color`
- `laser_warning_pulse_speed`
- `laser_beam_pulse_speed`
- `laser_beam_mid_thickness_ratio`
- `laser_beam_core_thickness_ratio`

激光总厚度在 `data/config/boss_balance_config.tres` 的 `laser_thickness`。

## UI 外观

优先改：

| 位置 | 用途 |
|---|---|
| `themes/default_theme.tres` | 全局 UI 颜色、字体、基础样式 |
| `themes/style_boxes/` | 按钮、面板等 StyleBox |
| `scenes/ui/**/*.tscn` | 具体屏幕、HUD、卡片 |

局部 UI 可能仍有 `theme_override_colors` 或脚本导出颜色。改大范围风格前先和程序确认，避免同一颜色有多个来源。

## 音效

音效文件可放在 `assets/` 下，格式建议 `.ogg` 或 `.wav`。当前部分音效引用仍在场景节点或脚本中，需要程序协助替换引用路径。不要直接删除旧音效文件。

## 常见任务

| 目标 | 操作 | 是否需要程序 |
|---|---|:---:|
| 换敌人贴图 | 打开 `scenes/entities/xxx.tscn`，改 `VisualRoot/Sprite2D.texture` | 否 |
| 换镜像敌人贴图 | 打开 `scenes/entities/mirror_grunt.tscn`，改 Sprite2D | 否 |
| 换玩家贴图 | 打开 `scenes/player.tscn`，改 `Sprite2D.texture` | 否 |
| 调过载火花 | 打开 `scenes/player.tscn`，改 `OverdriveSparkParticles` | 否 |
| 调爆炸粒子 | 打开 `scenes/effects/particles_explosion.tscn` | 否 |
| 调 Boss 激光颜色 | 当前需程序暴露/修改 BossController 默认值 | 是 |
| 新增完全独立敌人 | 新建 `.tscn` + `.tres` + 接入生成逻辑 | 是 |
| 替换 UI 主题 | 改 `themes/default_theme.tres` 和 StyleBox | 部分 |
| 替换音效引用 | 放入新音效后让程序改引用 | 是 |

## 不要做

- 不要改节点名，例如 `VisualRoot`、`Sprite2D`、`HitboxComponent`。
- 不要删除 `CollisionShape2D`、脚本、信号。
- 不要直接改 `data/enemies/*.tres` 的 `subtype`。
- 不要把图片放在项目根目录。
- 不要删除 `.uid`、`.import` 文件。

最后更新：2026-05
