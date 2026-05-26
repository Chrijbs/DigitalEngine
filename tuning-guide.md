# 游戏数值调整手册（策划用）

> 看完这份文档，你就能自己改游戏数值了。不需要碰一行代码。

---

## 一、你需要知道的三件事

1. **所有游戏数值都存在 `.tres` 文件里**，这些文件在 `data/` 目录下
2. **用 Godot 编辑器打开这些文件**，你会看到一个填表页面，直接填数字就行
3. **改完保存，启动游戏就能看到效果**，不需要重新编译

---

## 二、怎么打开数值文件

1. 打开 Godot 编辑器，加载本项目
2. 在左下角的 **"文件系统" (FileSystem)** 面板中，找到 `data/` 文件夹
3. 双击任意 `.tres` 文件，右边的 **"检查器" (Inspector)** 面板就会出现一个属性表
4. 直接修改表格里的数字
5. 修改完后，按 `Ctrl+S` 保存

**不要把 .tres 文件当成文本文件用记事本打开，用 Godot 编辑器。**

---

## 三、数值文件目录结构

```
data/
├── config/                      ← 全局机制参数（改一个值，影响全游戏）
│   ├── run_balance_config.tres  ← 核心平衡：得分、擦弹、过载、游戏区域
│   ├── time_config.tres         ← 时间流速、加减速手感
│   ├── damage_config.tres       ← 受伤无敌、救援濒死、受击抖动
│   ├── graze_energy_config.tres ← 擦弹能量、连击消耗、最大能量
│   ├── boost_catapult_config.tres← 弹射门参数
│   ├── boss_balance_config.tres ← Boss 难度、子弹、随从
│   ├── fx_config.tres           ← 屏幕震动、冲击波、暗角
│   ├── time_snap_burst_config.tres ← 时间定格、爆发、后坐力
│   ├── death_wall_config.tres   ← 死亡墙推进/后退速度
│   ├── coin_config.tres         ← 金币价值、磁铁拉力
│   ├── fever_config.tres        ← Fever 狂热模式
│   └── spawn_config.tres        ← 敌人生成间隙、难度曲线
│
├── enemies/                     ← 每种敌人的独立属性
│   ├── grunt.tres               ← 普通兵
│   ├── blocker.tres             ← 阻挡兵（会追踪玩家）
│   ├── rusher.tres              ← 冲刺兵（会冲撞）
│   ├── anchor.tres              ← 锚点兵（不受时间变速影响）
│   ├── unstable.tres            ← 爆炸兵（死亡爆炸）
│   ├── sinewave.tres            ← 正弦蛇行兵
│   ├── missile.tres             ← 导弹兵（追踪→锁定→冲刺）
│   └── spawner.tres             ← 母体兵（生成子敌人）
│
├── waves/                       ← 敌阵配置
├── boss/                        ← Boss 配置
└── run_buffs/                   ← 局内道具/Buff 配置
```

---

## 四、各配置文件速查

### 4.1 run_balance_config.tres — 核心平衡

| 分类 | 字段 | 默认值 | 说明 |
|---|------|--------|------|
| 速度模式 | `base_scroll_speed` | 360.0 | 基础卷轴速度 |
| 速度模式 | `slow_world_scale` | 0.52 | 慢速模式下世界速度倍率（越小越慢） |
| 速度模式 | `fast_world_scale` | 3.0 | 快速模式下世界速度倍率（越大越快） |
| 擦弹 | `slow_graze_distance` | 64.0 | 慢速模式擦弹判定距离 |
| 擦弹 | `normal_graze_distance` | 38.0 | 中速模式擦弹判定距离 |
| 擦弹 | `graze_score_slow` | 300.0 | 慢速擦弹得分 |
| 擦弹 | `graze_score_normal` | 190.0 | 中速擦弹得分 |
| 过载 | `fast_overdrive_threshold` | 0.72 | 过载触发门槛 |
| 过载 | `fast_overdrive_grace` | 1.25 | 过载宽限期（秒） |
| 过载 | `fast_overdrive_damage_per_second` | 4.5 | 过载时每秒扣时间 |
| 过载 | `fast_overdrive_hitbox_scale` | 0.22 | 过载时碰撞体积膨胀比例 |
| 喷射 | `boost_burst_threshold` | 0.68 | 喷射加速触发门槛 |
| 连击 | `combo_window_seconds` | 2.2 | 连击保持窗口（秒） |
| 连击 | `max_combo_stacks` | 12 | 最大连击层数 |
| 连击 | `combo_bonus_per_stack` | 0.16 | 每层连击得分倍率 |
| 得分 | `base_score_per_second` | 28.0 | 基础每秒得分 |
| 游戏区域 | `play_area_margin_left` | 96.0 | 左侧边界 |
| 游戏区域 | `play_area_top` | 180.0 | 顶部边界 |

### 4.2 time_config.tres — 时间流速

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `start_time_seconds` | 60.0 | 初始倒计时 |
| `max_time_seconds` | 120.0 | 时间上限 |
| `slow_timer_rate` | 2.0 | 慢速模式时间消耗倍率（越大时间走得越快） |
| `fast_timer_rate` | 0.45 | 快速模式时间消耗倍率（越小时间走得越慢） |
| `time_throttle_acceleration` | 0.65 | 加速手感 |
| `time_throttle_return_speed` | 0.42 | 回弹速度 |

### 4.3 damage_config.tres — 受伤与救援

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `invulnerable_duration` | 0.9 | 受伤无敌时长（秒） |
| `near_death_grace` | 3.0 | 濒死挣扎倒计时（秒） |
| `lives_decrement` | 1 | 每次受伤扣几条命 |
| `rescue_flash_interval` | 0.45 | 救援闪光持续（秒） |

### 4.4 graze_energy_config.tres — 擦弹能量

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `energy_gain_slow` | 8.0 | 慢速模式每次擦弹获得能量 |
| `energy_gain_normal` | 16.0 | 中速模式每次擦弹获得能量 |
| `energy_gain_fast` | 24.0 | 快速模式每次擦弹获得能量 |
| `max_energy` | 60.0 | 最大能量值 |
| `combo_drain_slow_mult` | 1.9 | 慢速模式连击消耗倍率 |
| `combo_drain_fast_mult` | 0.65 | 快速模式连击消耗倍率 |

### 4.5 boss_balance_config.tres — Boss 难度

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `laser_thickness` | 40.0 | Boss 激光射线粗细 |
| `boss_spawn_x` | 1850.0 | Boss 出生 X 坐标 |
| `bullet_speed` | 200.0 | Boss 子弹速度 |
| `bullet_lifetime` | 20.0 | Boss 子弹存活秒数 |
| `bullet_damage` | 1.0 | Boss 子弹伤害 |
| `bullet_rate_min` | 2.0 | 子弹发射间隔下限 |
| `minion_size` | Vector2(66,36) | 随从碰撞大小 |
| `minion_rate_min` | 2.5 | 随从生成间隔下限 |
| `shield_mult_floor` | 0.4 | 护盾倍率下限 |

### 4.6 death_wall_config.tres — 死亡墙

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `death_wall_slow_advance_speed` | 72.0 | 慢速模式推进速度 |
| `death_wall_normal_advance_speed` | 10.0 | 中速模式推进速度 |
| `death_wall_fast_retreat_speed` | 175.0 | 快速模式后退速度 |
| `death_wall_contact_grace` | 0.85 | 碰墙宽限期（秒） |
| `death_wall_damage_per_second` | 3.0 | 碰墙每秒扣时间 |
| `death_wall_start_offset` | 110.0 | 墙壁起始偏移 |
| `skill_death_wall_speed_max_multiplier` | 1.75 | 技能难度最大墙速倍率 |

### 4.7 spawn_config.tres — 敌人生成

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `difficulty_speed_growth` | 0.06 | 难度提升速度（越大敌人加速越快） |
| `formation_spawn_gap_min` | … | 敌阵间隔下限 |
| `formation_spawn_gap_max` | … | 敌阵间隔上限 |
| `formation_min_cooldown` | … | 敌阵冷却下限 |

### 4.8 coin_config.tres — 金币与磁铁

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `coin_score_value` | 35.0 | 每枚金币得分 |
| `coin_magnet_range` | 160.0 | 磁铁吸引范围 |
| `magnet_regular_max_speed` | 450.0 | 普通磁铁最大速度 |
| `magnet_regular_mult` | 7.0 | 普通磁铁拉力系数 |
| `magnet_ultimate_max_speed` | 800.0 | 终极磁铁最大速度 |
| `magnet_ultimate_range_offset` | 400.0 | 终极磁铁范围偏移 |
| `magnet_ultimate_mult` | 12.0 | 终极磁铁拉力系数 |

### 4.9 fx_config.tres — 视觉效果

| 字段 | 默认值 | 说明 |
|------|--------|------|
| `screen_shake_amount` | … | 屏幕震动强度 |
| `shake_duration` | … | 震动持续时长 |
| `pulse_magnetude` | … | 脉冲强度 |
| `collect_sound_volume` | … | 收集音效音量 |

---

## 五、修改敌人属性

每个敌人都有独立的 `.tres` 文件，在 `data/enemies/` 目录下。

### 打开方式

双击 `data/enemies/grunt.tres`（或你想改的敌人），右边会显示：

```
Visual
├── texture         ← 敌人贴图
└── material        ← 渲染材质

Gameplay
├── subtype         ← 敌人类型
├── scene           ← 敌人场景
├── base_size       ← 碰撞体积 (宽, 高)
├── base_speed_factor← 基础速度倍率
└── score_reward    ← 击杀得分

特殊行为：冲刺型
├── rush_delay      ← 冲刺前蓄力秒数
└── rush_speed      ← 冲刺速度

特殊行为：追踪型
├── track_vertical_speed    ← 追踪时垂直移动速度
└── track_activation_threshold ← 开始追踪的距离阈值

特殊行为：正弦型
├── sine_frequency  ← 正弦频率（越大抖得越快）
└── sine_amplitude  ← 正弦幅度（越大抖得越远）

特殊行为：导弹型
├── missile_track_duration  ← 追踪阶段秒数
├── missile_lock_duration   ← 锁定阶段秒数
└── missile_rush_speed      ← 冲刺速度

爆炸型
├── explosion_radius ← 爆炸半径
└── explosion_score  ← 爆炸得分
```

### 修改示例

**想让 "导弹兵" 追踪玩家更久？**
1. 打开 `data/enemies/missile.tres`
2. 把 `missile_track_duration` 从 `3.0` 改成 `5.0`
3. 保存

**想让 "爆炸兵" 爆炸范围更大？**
1. 打开 `data/enemies/unstable.tres`
2. 把 `explosion_radius` 从 `190.0` 改成 `250.0`
3. 保存

**想让敌人整体更快？**
- 改每个敌人的 `base_speed_factor`：打开对应的 `.tres`，改这个值
- 或者改全局的难度增长速度：打开 `data/config/spawn_config.tres`，改 `difficulty_speed_growth`

---

## 六、常见调整场景

| 想做的事情 | 改哪个文件 | 改哪个字段 |
|-----------|-----------|-----------|
| 让游戏整体变难 | `spawn_config.tres` | `difficulty_speed_growth` ↑ |
| 让游戏整体变简单 | `run_balance_config.tres` | `base_score_per_second` ↓, `start_time_seconds` ↑ |
| 让擦弹给更多能量 | `graze_energy_config.tres` | `energy_gain_normal` ↑, `energy_gain_fast` ↑ |
| 让死亡墙推进更慢 | `death_wall_config.tres` | 三个 `advance_speed` 都 ↓ |
| 让受伤无敌更短（更硬核） | `damage_config.tres` | `invulnerable_duration` ↓ |
| 让 Boss 更容易 | `boss_balance_config.tres` | `bullet_speed` ↓, `bullet_damage` ↓ |
| 让金币更值钱 | `coin_config.tres` | `coin_score_value` ↑ |
| 让震动更强 | `fx_config.tres` | `screen_shake_amount` ↑ |
| 让连击保持更久 | `run_balance_config.tres` | `combo_window_seconds` ↑ |
| 让特定敌人变强 | `data/enemies/xxx.tres` | 改对应敌人的 `base_speed_factor` |

---

## 七、重要规则

1. **改完就保存**，Ctrl+S
2. **改之前记下原来的值**，方便回调
3. **一次只改一个值**，改完就进游戏看效果，不要一次改一堆
4. **务必用 Godot 编辑器打开 .tres 文件**，不要用 Windows 记事本或 VS Code 直接编辑（会破坏文件格式）
5. **不要改 `subtype` 字段**，改了会导致敌人行为错乱
6. **如果有不确定的字段**，先问程序员
7. **所有数值都是"改完即生效"**，不需要重新编译或导出

---

## 八、紧急回退

如果改错了不知道改了什么：

1. 在 Godot 编辑器里，按 `Ctrl+Z` 撤销
2. 或者用 Git 回退（问程序员）

---

*最后更新：2026-03*
