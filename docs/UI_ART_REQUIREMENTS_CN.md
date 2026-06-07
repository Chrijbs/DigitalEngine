# UI 美术需求清单

本文件面向 UI/视觉美术，用于从当前 Godot 真实场景整理界面需求、层级和参考图 prompt。这里的 JSON 是美术需求结构，不是运行时配置；实际可编辑场景在 `scenes/ui/` 和 `scenes/meta/base_hub_2d.tscn`。

## 总体功能分组

- 主流程 UI：标题、存档、设置、出发准备。
- 局内 UI：HUD、暂停、升级选择、教程提示、死亡/结算。
- Hub UI：Hub 世界 HUD、底部交互提示、机库、任务板、技能终端、改装间、回收揭示。
- 调试 UI：局内 Cheat Panel、Hub Cheat Panel。
- 视觉覆盖层：屏幕效果、Hub 设施聚焦灰阶效果、世界像素化效果。
- 复用组件：列表项、资源 chip、消耗行、进度条、库存行、战利品揭示行。

## 视觉方向

```json
{
  "keywords": [
    "dark operator interface",
    "thin hairline panels",
    "instrument screen",
    "dense but readable",
    "world remains visible behind hub panels",
    "single strong accent per state"
  ],
  "references_to_extract_from": [
    "Linear: near-black canvas, restrained accent, hairline cards",
    "IBM Carbon: clear hierarchy, flat grid, functional spacing",
    "PlayStation: quiet chrome, large playable world / small editorial UI"
  ],
  "avoid": [
    "landing-page hero layout",
    "large explanatory text blocks",
    "decorative nested cards",
    "many saturated accent colors at the same time",
    "UI covering the focused hub facility"
  ]
}
```

## UI 结构 JSON

```json
{
  "schema": {
    "id": "stable_ui_id",
    "scene": "Godot scene path",
    "script": "Godot script path or null",
    "runtime_role": "玩家在这里完成什么",
    "structure": {
      "root": "top node",
      "regions": ["major layout areas"],
      "primary_controls": ["main buttons or input controls"],
      "dynamic_fields": ["runtime values"],
      "overlays": ["optional overlays"]
    },
    "artist_slots": ["replaceable visual requirements"],
    "reference_prompt": "prompt for generating visual references"
  },
  "screens": [
    {
      "id": "title_screen",
      "scene": "res://scenes/ui/title_screen_2d.tscn",
      "script": "res://scripts/ui/title_screen_2d.gd",
      "runtime_role": "游戏入口。玩家选择开始新存档、继续游戏、设置或退出。",
      "structure": {
        "root": "TitleScreen2D",
        "regions": [
          "Background",
          "SafeArea/Header: project label + version",
          "SafeArea/MainRow/CopyBlock: game title + subtitle",
          "SafeArea/MainRow/MenuPanel: vertical main menu"
        ],
        "primary_controls": ["StartButton", "ContinueButton", "SettingsButton", "QuitButton"],
        "dynamic_fields": ["ContinueButton enabled state", "settings repository applied state"],
        "overlays": []
      },
      "artist_slots": [
        "full-screen background treatment",
        "menu panel style",
        "title typography treatment",
        "button normal/hover/pressed/disabled states"
      ],
      "reference_prompt": "minimal dark sci-fi game title screen, large empty black canvas, small precision menu panel on the right, thin 1px lines, restrained cyan accent, retro instrument display typography, no illustration"
    },
    {
      "id": "save_slot_screen",
      "scene": "res://scenes/ui/save_slot_screen_2d.tscn",
      "script": "res://scripts/ui/save_slot_screen_2d.gd",
      "runtime_role": "选择 3 个存档槽位；新存档会从教程开始，继续游戏进入已有进度。",
      "structure": {
        "root": "SaveSlotScreen2D",
        "regions": [
          "Background",
          "SafeArea/Center/Panel: title + subtitle",
          "SlotList: Slot1/Slot2/Slot3",
          "ConfirmOverlay: overwrite confirmation"
        ],
        "primary_controls": ["Slot1", "Slot2", "Slot3", "BackButton", "CancelButton", "ConfirmButton"],
        "dynamic_fields": ["slot status", "coin count", "best score", "tutorial state", "updated time"],
        "overlays": ["ConfirmOverlay"]
      },
      "artist_slots": [
        "slot card states: empty/existing/selected/disabled",
        "overwrite warning modal",
        "save metadata icon set"
      ],
      "reference_prompt": "dark save slot selection UI, three stacked terminal cards, each card shows small metadata rows, crisp thin borders, one selected accent, compact console interface"
    },
    {
      "id": "settings_screen",
      "scene": "res://scenes/ui/settings_screen_2d.tscn",
      "script": "res://scripts/ui/settings_screen_2d.gd",
      "runtime_role": "真实设置页。控制主音量、音乐、音效、全屏和垂直同步。",
      "structure": {
        "root": "SettingsScreen2D",
        "regions": [
          "AudioPanel: Master/Music/SFX sliders",
          "DisplayPanel: fullscreen/vsync toggles",
          "ButtonRow: reset/back"
        ],
        "primary_controls": ["MasterSlider", "MusicSlider", "SfxSlider", "FullscreenToggle", "VsyncToggle", "ResetButton", "BackButton"],
        "dynamic_fields": ["percentage labels", "unavailable bus state"],
        "overlays": []
      },
      "artist_slots": [
        "slider track/fill/handle",
        "toggle on/off states",
        "panel and section dividers"
      ],
      "reference_prompt": "minimal settings screen for a dark technical game, two simple grouped panels, precise sliders, flat square controls, thin cyan focus ring, no decorative background"
    },
    {
      "id": "preparation_screen",
      "scene": "res://scenes/ui/preparation_screen_2d.tscn",
      "script": "res://scripts/ui/preparation_screen_2d.gd",
      "runtime_role": "出发前配置。玩家选择飞船、最多携带的技能树、进入基地或开始本局。",
      "structure": {
        "root": "PreparationScreen",
        "regions": [
          "Header: title + coin + back",
          "ShipPanel: selectable ship list",
          "TreePanel: selectable skill tree list",
          "ActionPanel: selected ship/tree summary + hub/shop/start",
          "ShopOverlay: ship/tree/permanent tabs + item list"
        ],
        "primary_controls": ["ship rows", "skill tree rows", "HubButton", "ShopButton", "StartButton", "Shop tabs", "SlotButton"],
        "dynamic_fields": ["wallet", "ship unlock/owned state", "skill slot count", "facility summary", "shop cost/lock state"],
        "overlays": ["ShopOverlay"]
      },
      "artist_slots": [
        "three-column preparation layout",
        "ship card visual slot",
        "skill tree card visual slot",
        "shop item row states",
        "loadout summary block"
      ],
      "reference_prompt": "pre-run loadout screen, dark grid UI, three balanced columns, left ship roster, center skill tree roster, right launch summary, compact data labels, thin neon green selected state"
    },
    {
      "id": "base_hub_world_ui",
      "scene": "res://scenes/meta/base_hub_2d.tscn",
      "script": "res://scripts/meta/base_hub_side_2d.gd",
      "runtime_role": "可移动基地场景。玩家在横板 Hub 中靠近设施交互、回收战利品、查看长期资源。",
      "structure": {
        "root": "BaseHubSide2D",
        "regions": [
          "UI/TopStatusBar: section + coin/material/best + guidance",
          "UI/CommandStrip: current interaction key and hint",
          "WorldDisplays/BaseCore: hub level progress in world",
          "Interactables: Hangar/MissionBoard/LaunchPad/SkillTerminal/Workshop/Collector"
        ],
        "primary_controls": ["movement", "Space/E interact", "Collector hold", "facility terminal open"],
        "dynamic_fields": ["wallet", "material total", "best score", "guidance text", "facility focus", "collector hold progress"],
        "overlays": ["HubCheatPanel", "FacilityFocusEffect", "TerminalHost"]
      },
      "artist_slots": [
        "top-right resource HUD",
        "bottom command strip",
        "facility icons/sprites",
        "base core display",
        "collector hold bar",
        "in-world labels"
      ],
      "reference_prompt": "side-view base hub game UI, dark industrial pixel world, small top-right resource strip, bottom interaction command bar, readable facility labels, camera-focused central station, UI leaves world visible"
    },
    {
      "id": "hub_hangar_terminal",
      "scene": "res://scenes/ui/hub_hangar_screen_2d.tscn",
      "script": "res://scripts/ui/hub_terminal_screen_2d.gd",
      "runtime_role": "机库。购买/选择飞船，查看当前飞船、飞船熟练度和下一目标。",
      "structure": {
        "root": "HubHangarScreen2D",
        "regions": [
          "left ListPanel: ship list + facility upgrade tab",
          "center world gap: focused hangar remains visible",
          "right RightScroll: selected ship detail + current status + costs",
          "bottom CloseButton"
        ],
        "primary_controls": ["ListTabButton", "FacilityTabButton", "ship row buttons", "DetailActionButton", "SecondaryButton", "CloseButton"],
        "dynamic_fields": ["pilot context", "loadout context", "ship stats", "unlock requirements", "wallet chips", "facility level/cost"],
        "overlays": []
      },
      "artist_slots": [
        "left roster card style",
        "selected ship detail block",
        "ship preview slot",
        "facility upgrade tab style"
      ],
      "reference_prompt": "game hangar management overlay, left aircraft roster, right stat inspector, transparent middle gap showing mechanical ship bay, dark hairline UI, concise Chinese labels"
    },
    {
      "id": "hub_mission_board_terminal",
      "scene": "res://scenes/ui/hub_mission_board_screen_2d.tscn",
      "script": "res://scripts/ui/hub_terminal_screen_2d.gd",
      "runtime_role": "任务板。查看当前任务、长期目标、挑战目标和设施升级。",
      "structure": {
        "root": "HubMissionBoardScreen2D",
        "regions": [
          "left tabs: current tasks / long-term goals / facility upgrades",
          "left list: mission or goal cards",
          "center world gap: mission board facility visible",
          "right detail panel: selected objective detail",
          "right info panel: total task state + progress meters"
        ],
        "primary_controls": ["ListTabButton", "GoalTabButton", "FacilityTabButton", "mission rows", "goal rows", "DetailActionButton", "CloseButton"],
        "dynamic_fields": ["mission progress", "difficulty", "reward coin", "stage/challenge status", "next mission/goal"],
        "overlays": []
      },
      "artist_slots": [
        "mission card states: active/complete/locked",
        "stage goal card style",
        "challenge card style",
        "progress meter variants"
      ],
      "reference_prompt": "mission board overlay for side-view base, left objective list, right progress inspector, central transparent window for physical task board, terminal-like dark UI, yellow reward accents"
    },
    {
      "id": "hub_skill_terminal",
      "scene": "res://scenes/ui/hub_skill_terminal_screen_2d.tscn",
      "script": "res://scripts/ui/hub_terminal_screen_2d.gd",
      "runtime_role": "技能终端。购买、携带、卸下技能树，查看技能树熟练度和槽位。",
      "structure": {
        "root": "HubSkillTerminalScreen2D",
        "regions": [
          "left ListPanel: skill tree list + facility upgrade tab",
          "center world gap: terminal remains visible",
          "right DetailPanel: selected skill tree",
          "right InfoPanel: equipped trees, mastery, slot/cost"
        ],
        "primary_controls": ["skill tree rows", "DetailActionButton", "SecondaryButton for slots", "FacilityActionButton", "CloseButton"],
        "dynamic_fields": ["equipped state", "slot count", "tree mastery", "unlock conditions", "costs"],
        "overlays": []
      },
      "artist_slots": [
        "skill tree row state",
        "equipped slot display",
        "skill mastery meter",
        "slot expansion cost module"
      ],
      "reference_prompt": "skill terminal management UI, left upgrade tree list, right selected skill details, central transparent space around glowing terminal, thin magenta/cyan accents, compact grid"
    },
    {
      "id": "hub_workshop_terminal",
      "scene": "res://scenes/ui/hub_workshop_screen_2d.tscn",
      "script": "res://scripts/ui/hub_terminal_screen_2d.gd",
      "runtime_role": "改装间。购买/升级永久加成，查看资源库存和设施升级。",
      "structure": {
        "root": "HubWorkshopScreen2D",
        "regions": [
          "left ListPanel: permanent upgrade list + facility upgrade tab",
          "center world gap: workshop facility visible",
          "right DetailPanel: selected upgrade effect/cost",
          "right InfoPanel: resource inventory + permanent progress"
        ],
        "primary_controls": ["permanent upgrade rows", "DetailActionButton", "FacilityActionButton", "CloseButton"],
        "dynamic_fields": ["upgrade level", "current/next value", "material inventory", "coin/material cost", "unlock requirements"],
        "overlays": []
      },
      "artist_slots": [
        "upgrade card states",
        "material inventory panel",
        "current vs next effect module",
        "facility upgrade module"
      ],
      "reference_prompt": "workshop upgrade overlay, dark technical crafting terminal, left upgrade catalogue, right resource and effect inspector, central visible machine, thin lines, amber cost highlights"
    },
    {
      "id": "loot_reveal_screen",
      "scene": "res://scenes/ui/loot_reveal_screen_2d.tscn",
      "script": "res://scripts/ui/loot_reveal_screen_2d.gd",
      "runtime_role": "回到基地后在收集器揭示本局带回资源。金币从 0 计数到总数，战利品按稀有度列表展示。",
      "structure": {
        "root": "LootRevealScreen2D",
        "regions": [
          "Dim/Panel/Header: title + status",
          "CoinPanel: animated coin total",
          "List: loot reveal rows",
          "Hint + AdvanceButton"
        ],
        "primary_controls": ["AdvanceButton"],
        "dynamic_fields": ["coin count-up", "loot rows", "rarity/order status", "button text"],
        "overlays": []
      },
      "artist_slots": [
        "coin count-up display",
        "loot row icon frame",
        "rarity color states",
        "collector reveal panel"
      ],
      "reference_prompt": "loot reveal panel in dark sci-fi base, coin total charging from zero at top, vertical item reveal list, rare item row glows last, compact terminal style"
    },
    {
      "id": "gameplay_hud",
      "scene": "res://scenes/ui/hud_2d.tscn + res://scenes/ui/hud_gameplay_overlay_2d.tscn",
      "script": "res://scripts/ui/hud_2d.gd",
      "runtime_role": "局内即时决策 HUD。显示分数、金币、时间、生命、能量、加速/减速、Burst、Snap、距离和路线段。",
      "structure": {
        "root": "HUD/GameplayRoot",
        "regions": [
          "ScoreValue + ScoreTitle",
          "CoinCluster",
          "TopEnergy",
          "HudModule: fast dial / slow dial / life row / time / burst dial / snap dial",
          "DistanceValue",
          "RouteSegmentValue",
          "NearDeathOverlay",
          "BacklashOverlay"
        ],
        "primary_controls": [],
        "dynamic_fields": ["score", "coins", "time", "reserve percent", "health", "burst cooldown", "snap cooldown", "distance", "route segment", "overlays"],
        "overlays": ["NearDeathOverlay", "BacklashOverlay"]
      },
      "artist_slots": [
        "dial arcs",
        "needle graphics",
        "heart full/empty",
        "energy bar",
        "near death/backlash overlay materials"
      ],
      "reference_prompt": "retro instrument gameplay HUD, compact cockpit telemetry, small circular dials, thin arcs and needles, black transparent overlay, high readability, no large panels"
    },
    {
      "id": "pause_screen",
      "scene": "res://scenes/ui/hud_pause_screen_2d.tscn",
      "script": "res://scripts/ui/hud_2d.gd",
      "runtime_role": "局内暂停。查看本局关键状态、当前任务，打开局内设置，返回标题或退出。",
      "structure": {
        "root": "PauseScreen",
        "regions": [
          "Background dim",
          "PausePanel: title/subtitle",
          "StatsGrid: score/time/coin/level",
          "MissionPanel: 3 mission labels",
          "Button rows",
          "SettingsPanel: audio/display controls"
        ],
        "primary_controls": ["ResumeButton", "RestartButton", "TitleButton", "SettingsButton", "QuitButton", "sliders/toggles", "ResetButton", "BackButton"],
        "dynamic_fields": ["stats values", "mission list", "settings values"],
        "overlays": ["SettingsPanel"]
      },
      "artist_slots": [
        "pause modal",
        "mission mini list",
        "settings subpanel",
        "button states"
      ],
      "reference_prompt": "pause menu overlay for dark arcade roguelite, small centered terminal panel, run stats grid, mission list, settings subpanel, flat thin line style"
    },
    {
      "id": "game_over_overlay",
      "scene": "res://scenes/ui/hud_game_over_screen_2d.tscn",
      "script": "res://scripts/ui/hud_2d.gd",
      "runtime_role": "局内失败瞬间的极简遮罩。当前只显示信号丢失文案，最终结算由 RunSummary 承担。",
      "structure": {
        "root": "GameOverScreen",
        "regions": [
          "Background",
          "Label"
        ],
        "primary_controls": [],
        "dynamic_fields": ["visible state"],
        "overlays": []
      },
      "artist_slots": [
        "failure flash / blackout treatment",
        "signal lost text style"
      ],
      "reference_prompt": "minimal signal lost game over overlay, dark fade, single centered warning label, subtle scanline or terminal failure feel, no buttons"
    },
    {
      "id": "upgrade_choice",
      "scene": "res://scenes/ui/upgrade_choice_2d.tscn",
      "script": "res://scripts/ui/upgrade_choice_2d.gd",
      "runtime_role": "局内升级选择。游戏暂停，玩家从 1-3 个候选加成中选择一个。",
      "structure": {
        "root": "UpgradeChoice2D",
        "regions": [
          "Overlay/Dim",
          "Panel: title + subtitle",
          "ChoiceRow: ChoiceA/ChoiceB/ChoiceC"
        ],
        "primary_controls": ["ChoiceA", "ChoiceB", "ChoiceC"],
        "dynamic_fields": ["upgrade name", "tree name", "tier", "description", "instant effect"],
        "overlays": []
      },
      "artist_slots": [
        "upgrade choice cards",
        "rarity/tier badge",
        "tree identity accent",
        "selection/hover states"
      ],
      "reference_prompt": "level-up choice overlay, three horizontal dark cards, each card has title, small tree tag, concise effect text, strong selected outline, no character art"
    },
    {
      "id": "tutorial_overlay",
      "scene": "res://scenes/ui/tutorial_overlay_2d.tscn",
      "script": "res://scripts/ui/tutorial_overlay_2d.gd",
      "runtime_role": "右上角教学/任务提示。显示标题、正文、目标和进度条。",
      "structure": {
        "root": "TutorialOverlay2D",
        "regions": [
          "Root/Panel: title/body/goal/progress"
        ],
        "primary_controls": [],
        "dynamic_fields": ["title", "body", "goal text", "progress percent"],
        "overlays": []
      },
      "artist_slots": [
        "small notification panel",
        "progress bar",
        "mission complete variant"
      ],
      "reference_prompt": "small top-right tutorial notification card, dark translucent panel, one progress bar, concise text hierarchy, unobtrusive over gameplay"
    },
    {
      "id": "run_summary",
      "scene": "res://scenes/ui/run_summary_2d.tscn",
      "script": "res://scripts/ui/run_summary_2d.gd",
      "runtime_role": "本局结算。常显结果/资源/成长，详细信息折叠展开，主操作是返回基地。",
      "structure": {
        "root": "RunSummary",
        "regions": [
          "Dim",
          "ResultStrip: score + coins + settlement",
          "SummarySections: outcome/resource/progression",
          "NextActionLabel",
          "ButtonRow: Base/Preparation/Details",
          "DetailsScroll: detailed breakdown"
        ],
        "primary_controls": ["BaseButton", "PreparationButton", "DetailsButton"],
        "dynamic_fields": ["score", "best score", "coins", "distance", "death reason", "performance highlight", "meta gains", "details"],
        "overlays": ["DetailsScroll when opened"]
      },
      "artist_slots": [
        "result strip",
        "three summary columns",
        "details expanded panel",
        "performance highlight treatment"
      ],
      "reference_prompt": "run summary results screen, dark analytics dashboard, big score strip, three concise stat columns, collapsible details area, primary action return to base"
    },
    {
      "id": "cheat_panel",
      "scene": "res://scenes/ui/cheat_panel_2d.tscn",
      "script": "res://scripts/ui/cheat_panel_2d.gd",
      "runtime_role": "局内开发测试面板。触发 Burst、加分、加时间、回能量、无敌。",
      "structure": {
        "root": "CheatPanel",
        "regions": ["Root/Panel/VBox"],
        "primary_controls": ["BurstButton", "ScoreButton", "TimeButton", "EnergyButton", "GodButton"],
        "dynamic_fields": ["button enabled state"],
        "overlays": []
      },
      "artist_slots": ["debug warning panel", "debug button style"],
      "reference_prompt": "developer debug overlay, compact warning terminal panel, stacked utility buttons, red/orange debug accent"
    },
    {
      "id": "hub_cheat_panel",
      "scene": "res://scenes/ui/hub_cheat_panel_2d.tscn",
      "script": "res://scripts/ui/hub_cheat_panel_2d.gd",
      "runtime_role": "Hub 开发测试面板。测试任务金币、收集器金币/战利品、揭示 UI、镜头聚焦和清理 FX。",
      "structure": {
        "root": "HubCheatPanel",
        "regions": ["Root/Panel/Margin/VBox"],
        "primary_controls": ["MissionCoinsButton", "CollectorCoinsButton", "CollectorCargoButton", "LootRevealButton", "CameraFocusButton", "ClearFxButton"],
        "dynamic_fields": ["StatusLabel"],
        "overlays": []
      },
      "artist_slots": ["debug compact panel", "status label treatment"],
      "reference_prompt": "small hub debug tool overlay, dark panel, diagnostic buttons, muted technical style"
    },
    {
      "id": "screen_effects",
      "scene": "res://scenes/ui/screen_effects_2d.tscn",
      "script": "res://scripts/ui/screen_effects_2d.gd",
      "runtime_role": "局内屏幕级视觉覆盖：像素化、Time Snap 冻结、Backlash、时间模式叠层、死亡灰阶。",
      "structure": {
        "root": "ScreenEffects",
        "regions": ["PixelizeLayer", "SnapLayer", "BacklashLayer", "TimeModeOverlayLayer", "RunEndDesaturateLayer"],
        "primary_controls": [],
        "dynamic_fields": ["shader uniforms", "transition alpha", "camera path"],
        "overlays": ["full-screen shader ColorRects"]
      },
      "artist_slots": ["shader look", "overlay colors", "transition timing reference"],
      "reference_prompt": "not a screen layout; generate VFX reference sheet for pixelize freeze, red backlash vignette, death desaturation fade, clean game-ready overlay examples"
    },
    {
      "id": "world_pixelize_effect",
      "scene": "res://scenes/ui/world_pixelize_effect_2d.tscn",
      "script": "res://scripts/ui/world_pixelize_effect_2d.gd",
      "runtime_role": "世界对象像素化效果层。用于玩家、敌人和拾取物的像素风处理，不应该影响背景、UI 或 HUD。",
      "structure": {
        "root": "WorldPixelizeEffect",
        "regions": [
          "PixelizeLayer"
        ],
        "primary_controls": [],
        "dynamic_fields": ["pixelize material uniforms", "visible state"],
        "overlays": ["world object pixelization pass"]
      },
      "artist_slots": [
        "pixel block size reference",
        "edge treatment reference",
        "tint-compatible shader look"
      ],
      "reference_prompt": "pixel art post-process reference for game sprites only, crisp blocky ship enemy and pickup silhouettes, clean hard pixel edges, UI and background unaffected"
    },
    {
      "id": "hub_facility_focus_effect",
      "scene": "res://scenes/ui/hub_facility_focus_effect_2d.tscn",
      "script": "res://scripts/ui/hub_facility_focus_effect_2d.gd",
      "runtime_role": "Hub 设施升级 Tab 视觉效果。进入设施升级时，除当前设施外世界渐变灰阶，UI 不受影响。",
      "structure": {
        "root": "HubFacilityFocusEffect2D",
        "regions": ["DesaturateRect", "FocusSprite"],
        "primary_controls": [],
        "dynamic_fields": ["focused sprite texture", "desaturation amount", "transition seconds"],
        "overlays": ["world-only desaturation"]
      },
      "artist_slots": ["desaturate shader behavior", "focused facility isolation treatment"],
      "reference_prompt": "hub facility focus overlay, world turns monochrome gradually while one machine remains colored, UI stays clean and unaffected, game interface VFX reference"
    }
  ],
  "shared_widgets": [
    {
      "id": "hub_terminal_item_row",
      "scene": "res://scenes/ui/widgets/hub_terminal_item_row_2d.tscn",
      "structure": {
        "root": "Button",
        "regions": ["Header: title + status", "BodyLabel", "CostLabel"]
      },
      "used_by": ["Hub hangar", "Hub mission board", "Hub skill terminal", "Hub workshop"],
      "artist_slots": ["normal/hover/selected/disabled card states"],
      "reference_prompt": "compact selectable row card, thin border, title status cost, terminal list item"
    },
    {
      "id": "resource_chip",
      "scene": "res://scenes/ui/widgets/resource_chip_2d.tscn",
      "structure": {
        "root": "PanelContainer",
        "regions": ["Icon", "NameLabel", "AmountLabel"]
      },
      "used_by": ["Hub terminal wallet", "cost rows", "resource inventory"],
      "artist_slots": ["small icon frame", "rarity/material color variants"],
      "reference_prompt": "tiny resource chip UI, icon plus label plus number, dark rectangular pill, thin border"
    },
    {
      "id": "progress_meter",
      "scene": "res://scenes/ui/widgets/progress_meter_2d.tscn",
      "structure": {
        "root": "VBoxContainer",
        "regions": ["Header title/value", "ProgressBar"]
      },
      "used_by": ["Hub terminal status", "mission progress", "mastery progress", "facility progress"],
      "artist_slots": ["bar background/fill", "completed/locked variants"],
      "reference_prompt": "thin progress meter, title and numeric value above, flat neon fill on dark track"
    },
    {
      "id": "cost_row",
      "scene": "res://scenes/ui/widgets/cost_row_2d.tscn",
      "structure": {
        "root": "VBoxContainer",
        "regions": ["TitleLabel", "ChipRow"]
      },
      "used_by": ["Hub terminal detail", "facility upgrades", "shop costs"],
      "artist_slots": ["cost title", "resource chip row spacing"],
      "reference_prompt": "compact cost row, grouped resource chips under small title, dark economy UI"
    },
    {
      "id": "resource_inventory_panel",
      "scene": "res://scenes/ui/widgets/resource_inventory_panel_2d.tscn",
      "structure": {
        "root": "PanelContainer",
        "regions": ["TitleLabel", "List of ResourceInventoryRow2D"]
      },
      "used_by": ["Hub workshop", "Hub detail panels"],
      "artist_slots": ["inventory panel", "resource rows", "empty state"],
      "reference_prompt": "small material inventory panel, rows of resource name amount category, dark list, clean dividers"
    },
    {
      "id": "loot_reveal_row",
      "scene": "res://scenes/ui/widgets/loot_reveal_row_2d.tscn",
      "structure": {
        "root": "PanelContainer",
        "regions": ["Icon", "NameLabel", "DetailLabel", "AmountLabel"]
      },
      "used_by": ["LootRevealScreen2D"],
      "artist_slots": ["loot icon frame", "rarity highlight", "amount badge"],
      "reference_prompt": "loot reveal list row, icon left, item name and rarity detail, amount right, rare row glow"
    },
    {
      "id": "preparation_buttons",
      "scene": "res://scenes/ui/widgets/preparation_ship_button_2d.tscn + preparation_skill_tree_button_2d.tscn + preparation_shop_row_button_2d.tscn",
      "structure": {
        "root": "Button",
        "regions": ["text-driven selectable card"]
      },
      "used_by": ["PreparationScreen", "ShopOverlay"],
      "artist_slots": ["ship/select/shop row card states"],
      "reference_prompt": "loadout selection card button, dark rectangular row, selected green outline, locked muted state"
    }
  ],
  "global_reference_prompts": {
    "full_ui_set": "complete UI style sheet for a dark retro-futuristic roguelite, title menu, save slots, loadout, hub terminal, mission board, run summary, settings, pause menu, thin 1px borders, near-black canvas, cyan/green/yellow semantic accents, dense but readable, no decorative gradients",
    "hub_terminal_set": "game hub terminal UI concept, left inventory/list panel, transparent center showing side-view base station, right detail inspector, bottom command strip, top-right resource HUD, dark industrial instrument style",
    "hud_set": "compact cockpit HUD for time-control arcade game, circular dials, cooldown needles, health hearts, energy bar, time reserve, minimal labels, transparent black, crisp vector lines",
    "negative_prompt": "large marketing hero, rounded bubbly mobile UI, fantasy parchment, glossy gradients, excessive icons, colorful rainbow panels, cluttered explanatory paragraphs, photorealistic humans"
  }
}
```

## 美术交付建议

1. 先做 `title_screen`、`hub_terminal_set`、`gameplay_hud` 三张风格关键图，确定整体语言。
2. Hub 四个终端共用同一布局语法，但每个设施需要不同主视觉资产：机库偏机械平台，任务板偏公告/回收奖励，技能终端偏数据屏，改装间偏工作台/材料。
3. HUD 已经是当前确认方向，除非明确重做，否则优先只替换仪表素材、心形、能量条和 shader 效果。
4. 所有可替换美术都应以真实 Godot Texture/Theme/StyleBox/ShaderMaterial 资源承载，不要让脚本生成长期 UI 样式。
