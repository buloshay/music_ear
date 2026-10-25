# 06. AuralVocal Studio —— 重构实施完整步骤手册 (Implementation Roadmap)

本文档基于以下 6 份核心规范文档整理，按代码依赖拓扑由底向上拆解为 **6 个标准实施阶段（Step 1 ~ Step 6）**，可直接作为重构开发与验收 Checklist 执行：
* `DESIGN.md`（总体产品重设计与核心代码骨架）
* `01_Architecture_And_Design_System.md`（四维一体导航拓扑与 Dark Studio 视觉系统）
* `02_Full_UI_Wireframes_And_Interactions.md`（全 8 页高保真 ASCII 交互原型）
* `03_Core_Audio_And_Storage_Engine.md`（核心音频合成、NSDF 基频检测与本地持久化引擎）
* `04_UIKit_Controllers_And_Canvas_Impl.md`（全套纯代码 UIKit 视图组件与控制器实现）
* `05_Anti_4_3_Migration_And_Review_SOP.md`（Apple 4.3 二进制去重、混淆与提审 SOP）

---

## 阶段总览与交付物矩阵

| 阶段 | 核心任务 | 目标新增/修改文件 | 依赖文档 | 阶段验收标准 |
| :--- | :--- | :--- | :--- | :--- |
| **Step 1** | 旧版清理、资源去重与工程环境基建 | 清理旧 SwiftUI 文件与音频资源；配置 `Info.plist` | `01` §4<br>`05` §5.3 | 工程内零 `SwiftUI` 引用、零 `.wav`/`.mp3` 切片文件、零第三方库依赖 |
| **Step 2** | 本地持久化与核心声学合成/检测引擎 | `AvsAcousticPersistenceStore.swift`<br>`PitchDetectorEngine.swift` | `03` §3.1–3.2<br>`DESIGN.md` §4.1 | 独立编译通过；支持三音色泛音合成、大提琴 Drone 持续音、防外放串音保护与 5 帧中值滤波基频检测 |
| **Step 3** | 60FPS 声学画布与音分表盘组件 | `AvsAcousticCanvasViews.swift` | `01` §4.1–4.2<br>`02` §2.4<br>`04` §4.1 | `AvsCentsGaugeBarView` 与 `RealTimePitchCanvasView` 纯代码布局无约束冲突，三态音高轨道与人声轨迹正常渲染 |
| **Step 4** | 首次启动 3 步生理音域校准向导 | `VocalRangeOnboardingVC.swift` | `02` §2.1<br>`04` §4.2 | 支持环境底噪检测、最低/最高音 22 帧稳定自动锁定、「跳过并使用默认」以及声部档案归档 |
| **Step 5** | 核心双模态工作台、四大 Tab 与启动路由 | `AuralVocalSessionVC.swift`<br>`AvsMainStudioTabs.swift`<br>`AppDelegate.swift` / `SceneDelegate.swift` | `01` §2–3<br>`02` §2.2–2.6<br>`04` §4.3–4.4 | 四大模块「先听后唱」闭环跑通；Intervals/Chords/Notes 为 2x2 矩阵，Melody 为 7 键唱名键盘 + 听写槽位 |
| **Step 6** | 4.3 符号审计、编译剥离与提审准备 | `audit_4_3_symbols.py`<br>Xcode `Build Settings` | `05` §5.2–5.6 | Python 审计脚本零报错；Archive 后 `otool -L` 无 `SwiftUI` 链接，`nm -gU` 无旧版业务符号残留 |

---

## Step 1：旧版清理、资源去重与工程环境基建

### 1.1 彻底移除旧版高危 4.3 资产与代码
1. **删除所有 SwiftUI 视图与旧版业务类**：
   - 排查并移除所有包含 `import SwiftUI` 的文件。
   - 确保工程中彻底清除以下旧版高危标识符：`AudioManager`、`SoundPlayer`、`QuizManager`、`QuestionModel`、`IntervalView`、`ChordView`、`MelodyView`、`NoteView`、`ScoreManager`、`SettingView`、`BaseViewModel`、`VocalPitchManager`。
2. **清空内置静态音频采样**：
   - 删除 Bundle 及 `Assets.xcassets` 中所有历史共用的钢琴单音 `.wav` / `.mp3` 音频切片，改由 Step 2 的 `PitchDetectorEngine` 纯数学实时合成。
3. **移除第三方库与旧版持久化**：
   - 移除 `AudioKit`、`SnapKit` 等共用第三方依赖，100% 使用原生 `AVAudioEngine`、`Accelerate (vDSP)` 与 `NSLayoutConstraint`。
   - 移除所有 `UserDefaults.standard` 的 `"score"`、`"level"` 等旧版键值读写代码。

### 1.2 配置权限与全局视觉规范常数
1. **配置 `Info.plist` 麦克风权限**：
   - 添加 `NSMicrophoneUsageDescription`：说明应用需要麦克风权限用于测定个人舒适音域边界，以及在视唱练耳双模态训练中实时计算人声音准偏差（Cents）。
2. **对齐 Dark Studio 视觉语义 Token（`01` §4.1–4.2）**：
   - **主背景 (`studioVoidBg`)**：`#0D0F18` / `RGB(13, 15, 24)`
   - **机架面板 (`rackPanelSurface`)**：`#161924` / `RGB(22, 25, 36)`
   - **金属描边 (`rackBezelBorder`)**：`#2A3042` / `RGB(42, 48, 66)`
   - **听觉识别青蓝 (`auralCyan`)**：`#00F2FE` / `RGB(0, 242, 254)`
   - **声乐采集珊瑚橙 (`vocalCoral`)**：`#FF5E62` / `RGB(255, 94, 98)`
   - **音准锁定翡翠绿 (`pitchLockedGreen`)**：`#00E676` / `RGB(0, 230, 118)`
   - **跑调/错误警示红 (`alertCrimson`)**：`#FF3B30` / `RGB(255, 59, 48)`
   - **高频数字防抖动规范**：所有实时刷新的频率（Hz）、音分（Cents）、分贝（dB）与计时标签，强制使用 `UIFont.monospacedSystemFont(ofSize:weight:)`。

---

## Step 2：实现本地持久化与核心声学引擎

### 2.1 创建 `AvsAcousticPersistenceStore.swift`（参照 `03` §3.2）
1. 定义 `AvsItemDiscrepancyRecord: Codable` 模型，记录各训练项的 `earAttempts`、`earCorrect`、`vocalAttempts`、`vocalFirstTryHit` 与 `averageCentsError`，并提供 `earAccuracy` 与 `vocalAccuracy` 计算属性。
2. 实现单例 `AvsAcousticPersistenceStore.shared`，使用 `FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)` 存储两个 JSON 归档文件：
   - `avs_vocal_profile_archive.json`：存储用户的生理音域模型 `UserAcousticProfile`，并通过文件是否存在判定 `hasCompletedOnboarding`。
   - `avs_ear_voice_telemetry.json`：存储耳音同步诊断记录，提供 `loadDiscrepancyRecords()`（内置 5 项初始基准数据）与 `recordCompletedDrill(title:earFirstTrySuccess:vocalFirstTrySuccess:centsError:)`。

### 2.2 创建 `PitchDetectorEngine.swift`（参照 `03` §3.1 与 `DESIGN.md` §4.1）
1. 实现基础声学模型与转换工具：
   - `UserAcousticProfile: Codable`（含 `lowestMidi`、`highestMidi`、`vocalClassifyName`，默认值为 `48 (C3) ~ 67 (G4)`）。
   - `AcousticPitchSnapshot`（含 `frequency`、`midiNote`、`noteName`、`centsDeviation`、`rmsDecibels`）。
   - `AvsSynthTimbre` 枚举（`.warmElectricPiano` 柔和电钢、`.acousticGuitar` 原声木吉、`.warmSynthPad` 温暖合成 Pad）。
   - `AcousticMath`（MIDI 转频率公式 $440.0 \times 2^{(midi - 69)/12}$、频率转最近邻 MIDI 与音分偏差、声部自动分类 `vocalClassification(lowMidi:highMidi:)`）。
2. **修复 `03` 文档第 140 行的排版乱序代码**：
   - 在 `03_Core_Audio_And_Storage_Engine.md` 中，`playReferenceSequence` 的采样循环末尾与 `toggleTonicDrone` 交界处有一行文字被乱序拼接。在编写 `PitchDetectorEngine.swift` 时，使用以下修复后的完整方法实现 `playReferenceSequence`、`toggleTonicDrone` 与 `synthesizeWaveSample`：

```swift
    // MARK: - 播放参考音序列（内置防扬声器外放回声自激保护）
    func playReferenceSequence(midiNotes: [Int], noteDuration: TimeInterval = 0.62, harmonic: Bool = false, completion: (() -> Void)? = nil) {
        guard !midiNotes.isEmpty else {
            completion?()
            return
        }
        
        // 关键防 Bug 机制：播放参考音期间自动挂起麦克风采集，防止扬声器声音被自己识别过关
        let wasCapturingMic = isCapturingMicrophone
        if wasCapturingMic {
            stopVocalPitchCapture()
        }
        
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        tonePlayerNode.stop()
        
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let totalSamples = harmonic
            ? AVAudioFrameCount(sampleRate * noteDuration)
            : AVAudioFrameCount(sampleRate * noteDuration * Double(midiNotes.count))
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples) else { return }
        buffer.frameLength = totalSamples
        guard let channelData = buffer.floatChannelData?[0] else { return }
        
        let framesPerNote = max(1, Int(sampleRate * noteDuration))
        
        for i in 0..<Int(totalSamples) {
            var sampleValue: Float = 0.0
            if harmonic {
                for midi in midiNotes {
                    let freq = AcousticMath.frequency(forMidi: midi)
                    sampleValue += synthesizeWaveSample(freq: freq, frame: i, totalFrames: Int(totalSamples))
                }
                sampleValue /= Float(max(1, midiNotes.count))
            } else {
                let noteIdx = min(i / framesPerNote, midiNotes.count - 1)
                let localFrame = i % framesPerNote
                let freq = AcousticMath.frequency(forMidi: midiNotes[noteIdx])
                sampleValue = synthesizeWaveSample(freq: freq, frame: localFrame, totalFrames: framesPerNote)
            }
            channelData[i] = sampleValue * 0.45
        }
        
        tonePlayerNode.scheduleBuffer(buffer, at: nil, options: .interrupts) { [weak self] in
            // 留出 80ms 房间混响消散时间再恢复麦克风
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                if wasCapturingMic {
                    self?.startVocalPitchCapture()
                }
                completion?()
            }
        }
        tonePlayerNode.play()
    }
    
    // MARK: - Cello Tonic Drone (首调大提琴持续背景音开关)
    func toggleTonicDrone(rootMidi: Int, enable: Bool) {
        if !enable {
            dronePlayerNode.stop()
            isPlayingDrone = false
            return
        }
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        dronePlayerNode.stop()
        
        let droneMidi = max(36, rootMidi - 12) // 低八度温暖大提琴铺底
        let freq = AcousticMath.frequency(forMidi: droneMidi)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let periodFrames = AVAudioFrameCount(sampleRate / Double(freq))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: periodFrames),
              let channelData = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = periodFrames
        
        for i in 0..<Int(periodFrames) {
            let t = Float(i) / Float(sampleRate)
            let w1 = sin(2.0 * .pi * freq * t)
            let w2 = 0.45 * sin(2.0 * .pi * (freq * 2.0) * t)
            let w3 = 0.20 * sin(2.0 * .pi * (freq * 3.0) * t)
            channelData[i] = (w1 + w2 + w3) * 0.12 // 极轻柔背景铺底，不干扰人声基频
        }
        
        dronePlayerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        dronePlayerNode.play()
        isPlayingDrone = true
    }
```

3. 实现 `startVocalPitchCapture()`、`stopVocalPitchCapture()` 与 `processMicrophoneBuffer(_:)`：
   - 使用 `vDSP_rmsqv` 计算 RMS 分贝值，当 `db <= -43.0` 时判定为环境底噪并清空滤波窗口。
   - 使用 `vDSP_dotpr` 计算归一化自相关（NSDF），要求周期相关性 `maxNormCorr >= 0.62` 过滤气音与杂音。
   - 通过 `medianWindowSize = 5` 的中值滤波窗口平滑基频，回调 `PitchDetectorEngineDelegate`。

---

## Step 3：实现 60FPS 声学画布与音分表盘组件

创建 `AvsAcousticCanvasViews.swift`（参照 `04` §4.1）：
1. **`AvsCentsGaugeBarView`（瞬时音分偏差表盘）**：
   - 构建 `-50c (偏低)`、`0c 准音中心`、`+50c (偏高)` 轨道、翡翠绿安全区（`safeZoneView`）与动态游标指针（`needleIndicator`）。
   - 实现 `updateCents(_ cents: Float?, isMatched: Bool)`，通过更新 `needleCenterXConstraint.constant` 并配合 `0.05s` 动画平滑反映实时音准偏差。
2. **`RealTimePitchCanvasView`（60FPS 实时人声音高轨迹与三态目标轨道画布）**：
   - 使用 5 层 `CAShapeLayer`：`gridLayer`（虚线音高参考网格）、`completedTrackLayer`（已唱准目标音块，翡翠绿）、`activeTrackLayer`（当前待唱目标音块，青蓝高亮）、`pendingTrackLayer`（尚未轮到的目标音块，暗灰）、`vocalTraceLayer`（实时人声包络曲线，珊瑚橙）。
   - 实现 `configureTargets(midiSequence:currentStepIndex:)`、`appendDetectedMidiFloat(_:)` 与 `resetTrace()`。

---

## Step 4：实现 Onboarding 三步生理音域校准向导

创建 `VocalRangeOnboardingVC.swift`（参照 `02` §2.1 与 `04` §4.2）：
1. 定义四阶段状态枚举 `CalibrationStep`：
   - `.ambientCheck`（Step 01/03 声学环境底噪与麦克风校准）
   - `.captureLowestPitch`（Step 02/03 测定最低舒适音 Chest Voice，提供 `🔊 播放基准引导音 (C3)`）
   - `.captureHighestPitch`（Step 03/03 测定最高舒适音 Mix/Head Voice）
   - `.completedSummary`（生成专属视唱练耳声学模型卡片，展示声部分类与有效半音跨度）
2. 实现右上角「跳过并使用默认」按钮（`handleSkipOnboarding`）与麦克风实时监听自动锁定逻辑（连续 `22` 帧保持同一 MIDI 音高即触发 `UINotificationFeedbackGenerator().notificationOccurred(.success)` 并自动推进至下一步）。
3. 校准完成后将 `UserAcousticProfile` 写入 `AvsAcousticPersistenceStore.shared.currentProfile` 并触发 `onCalibrationFinished` 回调切换主界面。

---

## Step 5：实现核心双模态工作台、四大 Tab 控制器与启动路由

### 5.1 创建 `AuralVocalSessionVC.swift`（参照 `02` §2.4 与 `04` §4.3）
1. 定义 `DrillCategory`（`.intervals`、`.chords`、`.melody`、`.notes`）与 `IntegratedDrillItem` 数据结构。
2. 实现题目自适应生成器：基于用户的 `userProfile.lowestMidi` 与 `highestMidi` 动态抽取根音 `rootMidi`，确保所有音程冠音、和弦分解琶音与 4 音短旋律 100% 落在用户舒适生理音域内。
3. 实现双模态状态机流转：
   - **Stage A (`stageA_EarRecognition`)**：
     - 若为 `Intervals` / `Chords` / `Notes`：展示底部 `2x2` 硬件按钮矩阵（`matrixContainerStack`）。
     - 若为 `Melody`：隐藏 `2x2` 矩阵，切换展示专属的 **7 键唱名默写键盘（`1 Do` ~ `7 Ti`）+ 顶部听写槽位（`melodySlotsLabel`）**，彻底消除四个模块 UI 同质化。
   - **Stage B (`stageB_VocalImitation`)**：
     - 听辨/默写正确后自动启动麦克风基频追踪（`pitchEngine.startVocalPitchCapture()`）。
     - 实时比对用户当前发声与 `targetMidiSequence[vocalNoteStepIndex]`：当 MIDI 音符匹配且音分误差 `abs(snap.centsDeviation) <= 35.0`（或半音距离 `<= 0.42`）时累加 `vocalHoldFrames`，集满后点亮当前音块并推进至下一个目标音（如音程的「根音 $\rightarrow$ 冠音」、和弦的「`1 - 3 - 5` 人声分解琶音」）。
   - **Stage C (`stageC_CompletedItem`)**：
     - 全部目标音块点亮后调用 `AvsAcousticPersistenceStore.shared.recordCompletedDrill(...)` 记录耳音同步数据，短暂展示完成状态后自动加载下一题。

### 5.2 创建 `AvsMainStudioTabs.swift`（参照 `02` §2.2–2.6 与 `04` §4.4）
在同一文件或分模块实现主 Tab 容器与 4 个一级页面控制器：
1. **`AvsMainTabBarController`**：配置深色录音室硬件风格 `UITabBarAppearance`，挂载 4 个带 `UINavigationController` 的子控制器。
2. **Tab 1 `DailyStudioDashboardVC`（今日训练舱）**：
   - 顶部声学状态铭牌（展示当前音域如 `A2-E4`、耳音同步指数、连续打卡天数，支持点击「重新校准音域」弹出 `VocalRangeOnboardingVC`）。
   - 今日 10 分钟视唱练耳三段式闭环课表卡片（开嗓激活 $\rightarrow$ 音程构唱 $\rightarrow$ 旋律视唱）与一键继续按钮。
   - 底部 `2x2` 专项模块工作台快速机架，点击对应卡片 Push 进入对应类别的 `AuralVocalSessionVC`。
3. **Tab 2 `ListenSingMatrixVC`（能力拓扑矩阵）**：
   - 顶部声学合成器调制台（切换柔和电钢/原声木吉/温暖 Pad 音色，控制大提琴持续音 Drone 开关）。
   - 板块切换器与阶段式闯关技能树节点卡片（点击节点直接启动对应难度的听唱闭环特训）。
4. **Tab 3 `VocalPitchSandboxVC`（声乐机能舱 / 发声实验室）**：
   - 练声曲选择器（五度音阶爬音 `1-2-3-4-5-4-3-2-1`、八度琶音跳音 `1-3-5-8-5-3-1`、长音气息稳定度训练）。
   - 半音移调器（`◀ 降半音(b)` / `升半音(#) ▶`）、钢琴导唱播放与 60FPS 实时跟唱轨迹监测。
5. **Tab 4 `AcousticProfileAnalyticsVC`（声学档案与图谱）**：
   - 顶部双维总览卡片（听觉辨识总准确率 vs 声乐模唱首发命中率）。
   - 耳音同步诊断矩阵列表（读取 `AvsAcousticPersistenceStore.shared.loadDiscrepancyRecords()`，自动标记 `✓ 耳音均衡`、`⚠ 听准唱偏` 或 `🚨 急需特训`）。
   - 底部「针对薄弱项启动 5 分钟纠偏特训」按钮。

### 5.3 挂载启动路由（`AppDelegate` / `SceneDelegate`）
在窗口初始化时检查 `AvsAcousticPersistenceStore.shared.hasCompletedOnboarding`：
- 若为 `false`：以 `VocalRangeOnboardingVC` 作为 `rootViewController`，并在其 `onCalibrationFinished` 回调中平滑切换为 `AvsMainTabBarController()`。
- 若为 `true`：直接以 `AvsMainTabBarController()` 作为 `rootViewController`。

---

## Step 6：针对 Apple 4.3 机审的符号审计、编译配置与提审验证

### 6.1 运行 Python 自动化高危符号审计脚本（参照 `05` §5.4）
在项目根目录创建并运行 `audit_4_3_symbols.py`，扫描全工程 `.swift` 文件：
```bash
python3 audit_4_3_symbols.py
```
确认输出为 `[✓ 审计通过] 工程中未检测到任何 SwiftUI 依赖或旧版高危类名！`。

### 6.2 配置 Xcode 编译期符号与反射元数据剥离（参照 `05` §5.2）
在 Xcode -> Target -> **Build Settings** 中将以下 5 项设置为开启状态：
* `Strip Swift Symbols` = `YES`
* `Reflection Metadata Level` = `None`
* `Deployment Postprocessing` = `YES`
* `Strip Linked Product` = `YES`
* `Strip Style` = `All Symbols`

### 6.3 Archive 打包后终端 Mach-O 二进制自检（参照 `05` §5.5）
导出 Archive `.app` 包后，在终端执行以下两条验证命令：
```bash
# 1. 验证是否彻底断开了 libswiftSwiftUI.dylib 链接（预期结果：无任何输出）
otool -L Path/To/AuralVocalStudio.app/AuralVocalStudio | grep -i "SwiftUI"

# 2. 验证二进制符号表中是否已剥离业务类名明文（预期结果：无任何输出）
nm -gU Path/To/AuralVocalStudio.app/AuralVocalStudio | grep -i "Quiz"
```

### 6.4 提审材料配置（参照 `05` §5.6）
1. 将 `05_Anti_4_3_Migration_And_Review_SOP.md` §5.6 中的英文说明模板填入 App Store Connect 的 **Review Notes**。
2. 按 45 秒分镜脚本（`00s-12s` 个人音域测定 $\rightarrow$ `13s-28s` Stage A/B 先听后唱闭环 $\rightarrow$ `29s-37s` Melody 7 键唱名默写键盘 $\rightarrow$ `38s-45s` 声乐机能舱与耳音偏差矩阵）录制真机实拍视频并上传至审核附件（Attachments）。
