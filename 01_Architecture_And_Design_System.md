# 01. AuralVocal Studio —— 产品架构与视觉设计系统规范

## 1. 核心重设计理念：从“工具拼凑”到“听唱闭环”

苹果审核指南 **Guideline 4.3 (Spam)** 与 **4.2 (Minimum Functionality)** 严厉打击将两个独立 App（练耳答题 + 声乐测音）简单通过底部 `UITabBarController` 生硬拼凑的行为。

### 1.1 产品全新定位与教学法闭环
* **产品定位**：AuralVocal Studio（视唱练耳与声乐机能全能工作站）
* **核心教学法逻辑（Listen $\rightarrow$ Internalize $\rightarrow$ Sing）**：基于伯克利视唱练耳体系（Solfège & Ear Training），将“听觉辨识（Ear）”与“声带肌肉复现（Vocal）”锁死在同一个任务闭环中——只有先听准音高与和声色彩，并在脑海中建立内心听觉（Audiation），才能通过麦克风精准模唱出来。
* **生理音域全局锚定（Adaptive Physiological Range）**：首次启动通过 60 秒声学校准测定用户的最低与最高舒适音（如 $A_2 - E_4$），并将该生理边界注入全局出题引擎。确保后续 **Intervals / Chords / Melody / Notes** 四大模块生成的每一道考题，100% 落在用户能够唱出的舒适区内。

---

## 2. 全新信息架构与控制器拓扑图 (Navigation Topology)

彻底废弃旧版 SwiftUI 网格菜单模板，采用 **100% 纯代码 UIKit (`UIViewController` + `NSLayoutConstraint` + `CAShapeLayer`)** 构建“四维一体”架构：

```text
App Launch (AppDelegate / SceneDelegate)
 │
 ├─ [首次启动 / 未校准] ──> VocalRangeOnboardingVC (3 步声学环境与个人音域测定向导)
 │                            │ (生成 UserAcousticProfile 并归档至 Application Support)
 └─ [已完成音域校准] ────> AvsMainTabBarController (自定义深色录音室硬件风格 TabBar)
                              │
                              ├─ Tab 1: DailyStudioDashboardVC 【今日训练舱】
                              │    ├─ 顶部声学状态铭牌 (音域边界 + 耳音同步指数 + 连续打卡)
                              │    ├─ 今日 10 分钟三段式视唱练耳闭环课表 (开嗓 -> 音程 -> 旋律)
                              │    └─ 四大专项快速启动机架 (Push 进入对应模式的 AuralVocalSessionVC)
                              │
                              ├─ Tab 2: ListenSingMatrixVC 【能力拓扑矩阵】
                              │    ├─ 顶部声学合成器调制台 (音色切换: 柔钢/原声吉他/温暖Pad + 容差调节)
                              │    ├─ 四大板块闯关技能树 (Intervals / Chords / Melody / Notes)
                              │    └─ Push ──> AuralVocalSessionVC 【核心听唱双模态工作台】
                              │
                              ├─ Tab 3: VocalPitchSandboxVC 【声乐机能舱 / 发声实验室】
                              │    ├─ 动态练声曲引擎 (五度爬音 / 八度琶音跳音 / 长音气息稳定度)
                              │    ├─ 半音移调器 (Transpose Up/Down) 与钢琴导唱
                              │    └─ 60FPS 实时基频曲线 + 颤音幅度 (Vibrato) 监测画布
                              │
                              └─ Tab 4: AcousticProfileAnalyticsVC 【声学档案与图谱】
                                   ├─ 听觉辨识率 vs 声乐首发命中率双维总览
                                   ├─ 耳音偏差诊断矩阵 (定位“听得出但唱不准”的薄弱音程/和弦)
                                   └─ 一键生成薄弱项 5 分钟纠偏特训
```

---

## 3. 核心板块“双模态联动”重构细则 (Dual-Mode Workflow)

打破原本四个板块全部使用“听音频 -> 点选四个文字按钮”的同质化设计，每个板块均具备专属的听觉交互与声乐复现机制：

| 板块名称 | Stage A：听觉辨识模态 (Ear Mode) | Stage B：声乐复现模态 (Sing Mode) | 专属差异化声学特性 |
| :--- | :--- | :--- | :--- |
| **01. Notes**<br>单音与调性感知 | 背景持续铺底大提琴主音（Cello Drone），播放目标音，用户点选首调音级（1 Do ~ 7 Ti）。 | 不给标准音提示，用户在持续音背景下直接用人声唱出目标音级，误差控制在 $\pm 35$ 音分内保持 0.6 秒。 | **Cello Tonic Drone**<br>持续低音参考系 |
| **02. Intervals**<br>音程距离构唱 | 播放上行、下行或和声音程，用户在 2x2 硬件按钮矩阵中辨别音程名称（含半音数提示）。 | 系统仅播放一次根音（Root），画布展示双阶梯目标音块，用户依次唱准「根音 $\rightarrow$ 冠音」完成音程构唱。 | **Bridge the Gap**<br>双阶梯音高跃迁轨道 |
| **03. Chords**<br>和弦色彩与琶音 | 支持柔钢/温暖 Pad 音色播放柱式和弦，用户辨别大三、小三、减三、增三或七和弦属性。 | 独创**人声分解琶音（Vocal Arpeggio）**：屏幕依次高亮 `1 - 3 - 5`（或 `1-3-5-7`）音高块，用户由低到高逐个唱准和弦内音。 | **Chord Deconstruction**<br>和弦内音分解模唱 |
| **04. Melody**<br>旋律听写与视唱 | 界面底部切换为 **7 键交互式唱名键盘**，用户按顺序弹奏默写听到的 4 音短旋律并填入顶部槽位。 | 默写正确后开启节拍器律动，用户对着麦克风连贯哼唱整条旋律（Echo Mode），同步比对音高与时值。 | **Interactive Piano Strip**<br>7 键默写槽位 + 整句跟唱 |

---

## 4. 全局视觉规范与声学录音室 UI 系统 (Dark Studio Design System)

为彻底消除与历史被拒 App 的截图相似性，全应用采用 **专业硬件合成器与数字音频工作站（DAW）** 暗黑高对比度工业风格。

### 4.1 色彩语义 Token 表
| 语义角色 | 代码常量名 | Hex 值 | RGB 参数 | 视觉应用场景 |
| :--- | :--- | :--- | :--- | :--- |
| **录音室深空底色** | `studioVoidBg` | `#0D0F18` | `(13, 15, 24)` | 全局 `UIViewController.view` 主背景 |
| **机架面板背景** | `rackPanelSurface`| `#161924` | `(22, 25, 36)` | 卡片、示波器画布、底部交互面板底色 |
| **机架金属描边** | `rackBezelBorder` | `#2A3042` | `(42, 48, 66)` | 1pt 卡片高光边框、坐标网格分割线 |
| **听觉识别青蓝** | `auralCyan` | `#00F2FE` | `(0, 242, 254)` | Stage A 状态指示、当前待唱激活框、主按钮 |
| **声乐采集珊瑚橙** | `vocalCoral` | `#FF5E62` | `(255, 94, 98)` | Stage B 麦克风激活、60FPS 实时人声轨迹线 |
| **音准锁定翡翠绿** | `pitchLockedGreen`| `#00E676` | `(0, 230, 118)` | 音分误差达标、已唱准点亮的目标音高块 |
| **跑调/错误警示红**| `alertCrimson` | `#FF3B30` | `(255, 59, 48)` | 听辨选错、环境噪音超标、严重跑调警示 |

### 4.2 字体排印与防抖动规范
* **高频刷新数字（Hz / Cents / dB / 计时）**：强制使用 `UIFont.monospacedSystemFont(ofSize:weight:)` 等宽数字字体，杜绝 60FPS 刷新时文本宽度变化引起的界面抖动。
* **触觉反馈引擎（Haptics）**：
  * 听辨点选正确：`UIImpactFeedbackGenerator(style: .medium)`
  * 声乐单音锁定完成：`UINotificationFeedbackGenerator().notificationOccurred(.success)`
  * 听辨点选错误：`UINotificationFeedbackGenerator().notificationOccurred(.error)`
