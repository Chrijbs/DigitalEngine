# 游戏美术资源替换手册（美术人员用）

> 看完这份文档，你就能自己换贴图、改颜色、调特效了。不需要碰一行代码。

---

## 一、你需要知道的三件事

1. **所有美术资源都在 `assets/` 目录下**，贴图是 `.png`，音效是 `.ogg`
2. **用 Godot 编辑器可以替换任何资源**，拖进去就行
3. **所有实体场景在 `scenes/entities/` 下**，打开场景就能换贴图、调颜色
4. **改完保存，启动游戏就能看到效果**

---

## 二、怎么打开和替换资源

1. 打开 Godot 编辑器，加载本项目
2. 在左下角的 **"文件系统" (FileSystem)** 面板中，找到你想改的目录
3. 把新贴图直接拖进 `assets/` 文件夹（或用 Windows 资源管理器复制到对应文件夹里）
4. Godot 会自动导入图片
5. 打开对应场景或检查器，把新贴图拖到 Texture 属性槽里
6. 按 `Ctrl+S` 保存

**重要：新贴图放到 `assets/` 目录后，Godot 会自动生成同名的 `.import` 文件。不要把 `.import` 文件删掉。**

---

## 三、资源目录结构

```
assets/
├── kenney/space_shooter/        ← 当前使用的太空射击素材包
│   ├── PNG/
│   │   ├── Enemies/             ← 敌人贴图 (20 张)
│   │   ├── Lasers/              ← 激光/子弹贴图 (48 张)
│   │   ├── Effects/             ← 特效贴图 (27 张)
│   │   ├── Meteors/             ← 陨石/危险物贴图 (20 张)
│   │   ├── Power-ups/           ← 道具/增益贴图 (32 张)
│   │   ├── Damage/              ← 伤害效果贴图 (9 张)
│   │   ├── UI/                  ← UI 贴图 (28 张)
│   │   └── Parts/               ← 零件/碎片贴图 (94 张)
│   ├── Backgrounds/             ← 背景贴图 (4 张)
│   ├── Bonus/                   ← 音效 + 字体
│   └── Spritesheet/             ← 精灵表 + 动画数据
│
├── ui/hud/                      ← HUD 界面图标 (5 张 SVG)
│
│ 实体场景 (每个敌人/道具一个独立场景)
scenes/
├── entities/                    ← 游戏实体场景
│   ├── grunt.tscn               ← 普通兵
│   ├── blocker.tscn             ← 阻挡兵
│   ├── rusher.tscn              ← 冲刺兵
│   ├── anchor.tscn              ← 锚点兵
│   ├── unstable.tscn            ← 爆炸兵
│   ├── sinewave.tscn            ← 蛇行兵
│   ├── missile.tscn             ← 导弹兵
│   ├── spawner.tscn             ← 母体兵
│   ├── clutcher.tscn            ← 抓取兵
│   ├── splitter.tscn            ← 分裂兵
│   ├── coin.tscn                ← 金币
│   ├── time_shard.tscn          ← 时间碎片
│   ├── boost_gate.tscn          ← 弹射门
│   ├── loot_pickup.tscn         ← Boss 掉落
│   ├── boss.tscn                ← Boss 本体
│   ├── boss_bullet.tscn         ← Boss 子弹
│   ├── boss_shield.tscn         ← Boss 护盾
│   └── gravity_hole.tscn        ← 重力洞
│
├── effects/                     ← 粒子特效场景
│   ├── particles_explosion.tscn ← 爆炸粒子
│   ├── particles_collect.tscn   ← 收集粒子
│   └── particles_graze.tscn     ← 擦弹粒子
│
├── ui/                          ← UI 界面场景 (21 个)
├── player.tscn                  ← 玩家角色场景
└── main.tscn                    ← 主场景
```

---

## 四、替换敌人/道具贴图

### 方法：打开实体场景，换 Sprite2D 的 Texture

1. 双击打开 `scenes/entities/grunt.tscn`（以普通兵为例）
2. 在右侧场景树 (Scene) 面板，找到 `Sprite2D` 节点并选中
3. 在右侧检查器 (Inspector) 面板，找到 **Texture** 属性
4. 从文件系统面板把新贴图拖到 Texture 槽里
5. 如果敌人的碰撞体积也需要调整，选中 `CollisionShape2D` 节点，修改 `Shape` 的 `size`
6. 按 `Ctrl+S` 保存场景

### 批量替换多个敌人贴图

- 打开每个 `.tscn` 文件，重复上述步骤
- 不要直接改 `.tres` 文件里的贴图引用——贴图在场景上，不在数据资源里

### 替换粒子特效

粒子特效在 `scenes/effects/` 下。打开对应 `.tscn`：
1. 找到 `GPUParticles2D` 节点
2. 在检查器里找到 **Texture**（有时叫 **Process Material → 纹理**）
3. 替换为新贴图
4. 可以调整 `amount`（粒子数量）、`lifetime`（存活时间）、颜色渐变 等参数

---

## 五、替换玩家角色贴图

### 方法 A：直接替换场景里的贴图

1. 双击打开 `scenes/player.tscn`
2. 找到 `Sprite2D` 节点
3. 把 Texture 属性换成新贴图
4. `Ctrl+S` 保存

### 方法 B：通过 main.tscn 的导出属性替换（全局）

`main.tscn` 上有几个 `@export` 纹理槽，可以在 Inspector 里直接换：
- `Background Texture` — 背景图
- `Player Texture` — 玩家贴图
- `Hazard Texture` — 危险物贴图
- `Time Shard Texture` — 时间碎片贴图
- `Boost Gate Texture` — 弹射门贴图
- `Speed Effect Texture` — 速度特效贴图

**打开 main.tscn → 选中 Main 节点 → 在 Inspector 里找到 "素材" 分组 → 拖入新贴图。**

---

## 六、调整玩家火焰喷射特效

火焰喷射用代码绘制，但颜色和大小已经暴露为 `@export` 属性，可以在检查器里调。

### 火焰颜色（已导出为 @export，在 Inspector 的 "Flame Colors" 分组）

1. 打开 `scenes/player.tscn`
2. 选中 Player 节点
3. 在 Inspector 里找到 **"Flame Colors"** 分组：
   - `Flame Glow Color` — 火焰光晕颜色
   - `Flame Line Color` — 火焰线条颜色
   - `Flame Burst Flame Color` — 喷射爆发颜色
   - `Flame Burst Circle Color` — 喷射爆发光晕

### Fever 狂热模式火焰颜色

在 **"Fever Flame"** 分组：
- `Fever Flame Hue Speed` — 彩虹变色速度（越大变色越快）
- `Fever Flame Saturation` — 饱和度
- `Fever Flame Value` — 亮度

### 火焰大小和形状

在 **"Flame Geometry"** 分组：
- `Flame Pulse Speed` — 火焰跳动速度
- `Flame Glow Radius Base` / `Flame Glow Radius Charge` — 光晕大小
- `Flame Line Count` — 火焰线条数量
- `Flame Line Thickness Base` — 线条粗细
- `Flame Line Length Base` / `Flame Line Length Charge` — 线条长度
- `Flame Burst Line Count` — 喷射爆发线条数量
- `Flame Burst Line Thickness Base` — 喷射爆发线条粗细
- `Flame Burst Length Base` / `Flame Burst Length Charge` — 喷射爆发长度

---

## 七、调整玩家模式颜色

玩家在不同速度模式下颜色不同，这些颜色可以在 Inspector 里改：

在 **"Sprite Tints"** 分组：
- `Sprite Normal Color` — 中速模式颜色
- `Sprite Fast Color` — 快速模式颜色（默认橙色）
- `Sprite Slow Color` — 慢速模式颜色（默认蓝色）
- `Sprite Invulnerable Alpha` — 无敌闪烁时的透明度

### 慢速模式指示器（绿色光环）

在 **"Slow Mode Indicator"** 分组：
- `Slow Indicator Radius` — 光环半径
- `Slow Indicator Ring Color` — 光环颜色
- `Slow Indicator Ring Thickness` — 光环粗细
- `Slow Indicator Inner Circle Color` — 中心圆颜色

### 受伤闪烁

在 **"Hit Flash"** 分组：
- `Hit Flash Color` — 闪烁颜色
- `Hit Flash Duration` — 闪烁持续秒数

---

## 八、调整 Boss 激光特效

Boss 的激光视觉参数已导出，在 `boss_controller.gd` 的 Inspector 中：

在 **"Laser Visuals"** 分组：
- `Laser Warning Color` — 激光预警线颜色
- `Laser Warning Pulse Speed` — 预警线闪烁速度
- `Laser Beam Outer Color` — 激光束外圈颜色
- `Laser Beam Core Color` — 激光束核心颜色（白色高亮）
- `Laser Beam Pulse Speed` — 激光脉冲速度
- `Laser Beam Mid Thickness Ratio` — 中层粗细比例
- `Laser Beam Core Thickness Ratio` — 核心粗细比例

激光总厚度在 `data/config/boss_balance_config.tres` 的 `Laser Thickness` 字段。

---

## 九、调整 UI 界面外观

### 方法 A：修改全局 Theme（推荐）

`themes/default_theme.tres` 定义了 23 个语义化颜色常量：
1. 双击打开 `themes/default_theme.tres`
2. 在 Inspector 里找到 **Colors** 分组
3. 修改需要的颜色：
   - `color_danger` — 危险/警告红色
   - `color_text_primary` — 主文字颜色
   - `color_combo_gold` — 连击金色
   - `color_time_green` — 时间绿色
   - `color_energy_full` — 能量满蓝色
   - `color_heart_full` — 生命心红色
   - `color_slow_mode` — 慢速模式蓝色
   - `color_fast_mode` — 快速模式橙色
   - 等等 15 个其他语义颜色
4. `Ctrl+S` 保存

### 方法 B：修改按钮样式

`themes/style_boxes/` 下有 3 个按钮样式资源：
- `button_normal.tres` — 普通状态
- `button_hover.tres` — 悬停状态
- `button_pressed.tres` — 按下状态

双击打开即可修改背景色、边框色、圆角等。

### 方法 C：修改各 UI 场景的 @export 属性

大部分 UI 脚本已将视觉参数通过 `@export` 暴露：
- `cheat_console.gd` — 面板、按钮、标题的颜色/字号/圆角，每个按钮强调色
- `player_pressure_bar.gd` — 油压条颜色和阈值
- `boss_heart.gd` — Boss 生命条填充/空颜色 + 贴图
- `evolution_card.gd` — 悬停颜色

打开对应 `.tscn` 场景，选中对应节点，在 Inspector 里修改。

---

## 十、替换音效

音效在 `assets/kenney/space_shooter_raw/Bonus/` 目录下。

1. 把新音效文件（支持 `.ogg`、`.wav`、`.mp3`）复制到对应目录
2. Godot 会自动导入
3. 音效在场景节点上用 `AudioStreamPlayer` 引用。如果你想替换某个音效，需要让程序员帮忙改引用路径。

**目前音效引用在 `FXController` 和 `SoundManager` 脚本中，暂未全部导出为 Inspector 属性。这部分需要程序员协助。**

---

## 十一、常见替换场景

| 想做的事情 | 操作 | 需要编程知识 |
|-----------|------|:---:|
| 换敌人贴图 | 打开 `scenes/entities/xxx.tscn` → 改 Sprite2D Texture | 否 |
| 换玩家贴图 | 打开 `scenes/player.tscn` → 改 Sprite2D Texture | 否 |
| 换背景图 | 打开 `scenes/main.tscn` → 改 Main 节点的 Background Texture | 否 |
| 换金币/道具贴图 | 打开对应 `.tscn` → 改 Sprite2D Texture | 否 |
| 调火焰颜色/大小 | 打开 `scenes/player.tscn` → 改 Flame 分组属性 | 否 |
| 调玩家模式颜色 | 打开 `scenes/player.tscn` → 改 Sprite Tints 分组 | 否 |
| 调 Boss 激光颜色 | 打开主场景，选中 BossController → 改 Laser Visuals 分组 | 否 |
| 调 UI 全局颜色 | 打开 `themes/default_theme.tres` → 改 Colors | 否 |
| 调按钮样式 | 打开 `themes/style_boxes/` → 改对应 .tres | 否 |
| 调油压条颜色 | 打开场景，选中 PlayerPressureBar → 改 Colors 分组 | 否 |
| 调粒子特效 | 打开 `scenes/effects/xxx.tscn` → 改 GPUParticles2D | 部分 |
| 换音效 | 复制新音效到目录，需要程序员改引用 | 是 |
| 新增实体/敌人 | 创建新 .tscn，需要代码支持 | 是 |
| 换 HUD 图标 | 替换 `assets/ui/hud/` 下的 SVG 文件 | 否 |

---

## 十二、重要规则

1. **改前备份**，复制原文件或记下原值
2. **一次只改一个东西**，改完就进游戏看效果
3. **新贴图请放到 `assets/` 目录下**，不要放在项目根目录
4. **不要移动或删除 `.import` 文件**，每个图片/音效都有一个对应的 `.import`
5. **不要直接改 `.tscn` 和 `.tres` 文件为文本**，务必用 Godot 编辑器打开
6. **贴图文件名不要用中文和特殊字符**
7. **如果改完游戏报错白屏**，撤销刚才的修改，或者用 Git 回退
8. **不要改节点名字**（场景树里的节点名），改名会导致代码找不到节点
9. **不要新增或删除场景里的节点**，只修改已有节点的属性

---

## 十三、紧急回退

如果你改错了不知道改了什么：

1. 在 Godot 编辑器里，按 `Ctrl+Z` 撤销
2. 如果已经保存：用 Git 回退（问程序员）
3. 如果连场景都打不开：问程序员从 Git 恢复

---

## 十四、需要程序员协助的事情

以下操作目前不能通过 Inspector 完成，需要找程序员：

1. **更换音效引用** — 音效文件路径写在了代码里
2. **新增敌人或道具** — 需要新建 `.tscn` + `.tres` + 代码注册
3. **更换 UI 布局** — 布局写在了 `.tscn` 文件里，改位置/大小需要程序员
4. **更换玩家后备精灵（没有 Sprite2D 时的 fallback）** — 已经导出为 "Fallback Sprite" 分组，可以调啦
5. **更换粒子材质/Shader** — 需要程序员修改 `GDScript` 或 `ShaderMaterial`
6. **UI 场景中的内联颜色覆盖** — 部分 `.tscn` 文件在节点上直接写了 `theme_override_colors`，这些需要程序员统一到 Theme 里

---

*最后更新：2026-03*
