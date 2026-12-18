// SkydiveVoice — 把 Skydive 浮层上的屏幕文字读出来的菜单栏小工具。
//
// 它不修改 Skydive，也不联网：CGWindowList 找 layer-102 浮层 → screencapture -l 截图
// → Vision OCR → 文字稳定后只读新增部分 → /usr/bin/say（默认 Tingting）。
//
// 权限：只需要“屏幕录制”。第一次启动会请求；授权后要重新打开本 App。
// 调试：设置环境变量 SKYDIVEVOICE_LOG=/path/to/log 可写一行行调试日志（默认不写盘）。

import AppKit
import CoreGraphics
import Vision
import ImageIO
import ApplicationServices

// MARK: - OCR 核心

struct OverlayWindow {
    let number: CGWindowID
    let width: Double
    let height: Double
}

func skydiveOverlayWindows() -> [OverlayWindow] {
    guard let raw = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        as? [[String: Any]] else { return [] }
    var out: [OverlayWindow] = []
    var seen = Set<UInt32>()
    for info in raw {
        guard (info[kCGWindowOwnerName as String] as? String) == "Skydive" else { continue }
        let layer = (info[kCGWindowLayer as String] as? NSNumber)?.intValue ?? -1
        guard layer == 102 else { continue }
        guard let num = (info[kCGWindowNumber as String] as? NSNumber)?.uint32Value, num != 0 else { continue }
        guard let dict = info[kCGWindowBounds as String] as? NSDictionary,
              let rect = CGRect(dictionaryRepresentation: dict) else { continue }
        guard rect.width >= 160, rect.height >= 80 else { continue }
        guard seen.insert(num).inserted else { continue }
        out.append(OverlayWindow(number: num, width: rect.width, height: rect.height))
    }
    return out.sorted { $0.number < $1.number }
}

func captureWindow(_ id: CGWindowID, to path: String) -> Bool {
    try? FileManager.default.removeItem(atPath: path)
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-x", "-l", String(id), "-t", "png", path]
    p.standardOutput = FileHandle.nullDevice
    p.standardError = FileHandle.nullDevice
    do {
        try p.run()
        p.waitUntilExit()
    } catch { return false }
    return p.terminationStatus == 0 && FileManager.default.fileExists(atPath: path)
}

func ocrImage(at path: String) -> String {
    let url = URL(fileURLWithPath: path) as CFURL
    guard let src = CGImageSourceCreateWithURL(url, nil),
          let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return "" }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = ["zh-Hans", "en-US"]
    req.usesLanguageCorrection = true
    let handler = VNImageRequestHandler(cgImage: cg, options: [:])
    do { try handler.perform([req]) } catch { return "" }
    let obs = (req.results ?? []).compactMap { o -> (String, CGRect)? in
        guard let c = o.topCandidates(1).first, c.confidence >= 0.4 else { return nil }
        let s = c.string.trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? nil : (s, o.boundingBox)
    }.sorted { a, b in
        if abs(a.1.midY - b.1.midY) > 0.02 { return a.1.midY > b.1.midY }
        return a.1.midX < b.1.midX
    }
    return obs.map { $0.0 }.joined(separator: "\n")
}

/// 比较、朗读用的规范化文本：去空白，去掉句末标点。
func canonical(_ s: String) -> String {
    var t = s.filter { !$0.isWhitespace && !$0.isNewline }
    // OCR 会把 Skydive 生成中的小圆点读成 ●，必须当句末标点一起剥掉。
    let ends: Set<Character> = ["。", ".", "!", "！", "?", "？", "，", ",", "；", ";", "：", ":", "●", "•", "·", "…"]
    while let last = t.last, ends.contains(last) { t.removeLast() }
    return t
}

func similarity(_ a: String, _ b: String) -> Double {
    let x = Array(a), y = Array(b)
    if x.isEmpty && y.isEmpty { return 1 }
    if x.isEmpty || y.isEmpty { return 0 }
    var prev = Array(0...y.count), cur = prev
    for i in 1...x.count {
        cur[0] = i
        for j in 1...y.count {
            cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (x[i - 1] == y[j - 1] ? 0 : 1))
        }
        swap(&prev, &cur)
    }
    return 1.0 - Double(prev[y.count]) / Double(max(x.count, y.count))
}

/// new 里相对 old 新增的部分。Skydive 会把新气泡叠在旧气泡上面，
/// 所以新增可能出现在末尾（流式增长）也可能出现在开头（新回复压在上面）。
func trimLeadPunc(_ s: String) -> String {
    let punc: Set<Character> = ["。", ".", "，", ",", "！", "!", "？", "?", "；", ";", "：", ":", " ", "\n", "\t"]
    var t = s
    while let f = t.first, punc.contains(f) { t.removeFirst() }
    return t
}

func newPart(old: String, new: String) -> String {
    let o = canonical(old), n = canonical(new)
    var d: String
    if n == o { return "" }
    else if o.isEmpty { d = n }
    else if n.hasPrefix(o) { d = String(n.dropFirst(o.count)) }
    else if n.hasSuffix(o) { d = String(n.dropLast(o.count)) }
    else if o.hasPrefix(n) || o.hasSuffix(n) { return "" }
    else if similarity(n, o) >= 0.88 { return "" }
    else { d = n }
    return trimLeadPunc(d)
}

// MARK: - Skydive 的 “Working” 状态（辅助功能）

func axAttr(_ e: AXUIElement, _ key: String) -> AnyObject? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(e, key as CFString, &v) == .success ? v : nil
}

func axHasWorking(_ e: AXUIElement, _ depth: Int = 0) -> Bool {
    if let d = axAttr(e, kAXDescriptionAttribute) as? String, d.contains("Working") { return true }
    if depth > 12 { return false }
    if let cs = axAttr(e, kAXChildrenAttribute) as? [AXUIElement] {
        for c in cs { if axHasWorking(c, depth + 1) { return true } }
    }
    return false
}

/// nil = 没有辅助功能权限；true/false = 是否正在 Working。
func skydiveWorkingState() -> Bool? {
    guard AXIsProcessTrusted() else { return nil }
    for app in NSWorkspace.shared.runningApplications where app.bundleIdentifier == "com.openai.sky.dive" {
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(axApp, 0.3)
        guard let wins = axAttr(axApp, kAXWindowsAttribute) as? [AXUIElement] else { continue }
        for w in wins { if axHasWorking(w) { return true } }
    }
    return false
}

// MARK: - 音色与“贾维斯口吻”

struct VoiceProfile {
    let id: String
    let title: String
    let edgeVoice: String?   // Edge 神经语音（旧的免费方案）
    let doubaoVoice: String? // 豆包 Seed TTS 3.0 的 voice_id（更快的付费/试用方案）
    let localVoice: String
    let edgeRate: String
    let edgePitch: String
}

let voiceProfiles: [VoiceProfile] = [
    VoiceProfile(id: "doubao-yichen", title: "豆包 · 儒雅逸辰（在线 · 情感）", edgeVoice: nil,
                 doubaoVoice: "multi_male_ruyayichen_v3_uranus_bigtts",
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "doubao-qingnian", title: "豆包 · 儒雅青年（在线 · 情感）", edgeVoice: nil,
                 doubaoVoice: "multi_male_ruyaqingnian_v3_uranus_bigtts",
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "edge-yunxi", title: "云希 · 贾维斯（在线）", edgeVoice: "zh-CN-YunxiNeural",
                 doubaoVoice: nil,
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "edge-yunyang", title: "云扬 · 沉稳（在线）", edgeVoice: "zh-CN-YunyangNeural",
                 doubaoVoice: nil,
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "edge-yunjian", title: "云健 · 有力（在线）", edgeVoice: "zh-CN-YunjianNeural",
                 doubaoVoice: nil,
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "edge-xiaoxiao", title: "晓晓 · 温暖（在线）", edgeVoice: "zh-CN-XiaoxiaoNeural",
                 doubaoVoice: nil,
                 localVoice: "Tingting", edgeRate: "-8%", edgePitch: "-2Hz"),
    VoiceProfile(id: "local-tingting", title: "婷婷（本机 · 离线）", edgeVoice: nil, doubaoVoice: nil,
                 localVoice: "Tingting", edgeRate: "+0%", edgePitch: "+0Hz"),
    VoiceProfile(id: "local-eddy", title: "Eddy（本机 · 离线）", edgeVoice: nil, doubaoVoice: nil,
                 localVoice: "Eddy", edgeRate: "+0%", edgePitch: "+0Hz"),
]

func voiceProfile(_ id: String) -> VoiceProfile {
    voiceProfiles.first(where: { $0.id == id }) ?? voiceProfiles[0]
}

struct SpeedChoice {
    let title: String
    let edgeRate: String
    let localRate: Int
}

let speedChoices: [SpeedChoice] = [
    SpeedChoice(title: "很慢", edgeRate: "-20%", localRate: 150),
    SpeedChoice(title: "慢", edgeRate: "-14%", localRate: 180),
    SpeedChoice(title: "默认", edgeRate: "-8%", localRate: 210),
    SpeedChoice(title: "快", edgeRate: "+5%", localRate: 240),
    SpeedChoice(title: "很快", edgeRate: "+20%", localRate: 275),
]

/// Edge 的 -8% / +20% 换成豆包接口的倍率 0.92 / 1.20。
func doubaoRate(_ edgeRate: String) -> Double {
    let n = edgeRate.replacingOccurrences(of: "%", with: "")
    return 1.0 + (Double(n) ?? 0) / 100.0
}

func pitchHz(_ pitch: String) -> Int {
    Int(pitch.replacingOccurrences(of: "Hz", with: "")) ?? 0
}

/// 管家口吻：少一点感叹号，多一个“先生，”，把“你”换成“您”。只改朗读文本，不改 Skydive。
func jarvisStyled(_ raw: String) -> String {
    var t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !t.isEmpty else { return t }
    t = t.replacingOccurrences(of: "！", with: "。")
    t = t.replacingOccurrences(of: "!", with: "。")
    t = t.replacingOccurrences(of: "你", with: "您")
    let hasHan = t.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
    if hasHan {
        let prefixes = ["先生", "女士", "小姐", "少爷", "您好"]
        if !prefixes.contains(where: { t.hasPrefix($0) }) { t = "先生，" + t }
    }
    if let last = t.last, !"。.?!？；;".contains(last) { t.append("。") }
    return t
}

// MARK: - 后台监听 / 朗读

final class VoiceEngine {
    struct WindowState {
        var lastSeen: String
        var lastStable: String
        var lastChangeAt: Date
    }

    private let q = DispatchQueue(label: "local.skydivevoice.engine", qos: .utility)
    private var windowStates: [CGWindowID: WindowState] = [:]
    private var recentSpoken: [(text: String, at: Date)] = []
    private var firstScanDone = false
    private var sawWorking = false
    private var fastUntil = Date.distantPast

    // 只在主线程改 paused；worker 读取。
    private var _paused = false
    var isPaused: Bool { _paused }
    private var stopRequested = false
    private var started = false

    var voiceID = "edge-yunxi"
    var jarvisTone = true
    var speedIndex = 2
    var settle = 1.2
    var interval = 0.5

    // 主线程 UI 可读
    private(set) var isSpeaking = false
    private(set) var lastSpoken: String = ""
    var onStateChanged: (() -> Void)?

    private let tmpDir = FileManager.default.temporaryDirectory.path
    private let logPath: String? = {
        if let p = ProcessInfo.processInfo.environment["SKYDIVEVOICE_LOG"], !p.isEmpty { return p }
        // 调试用：touch /tmp/skydivevoice-debug-on 后重启 App 就会写 /tmp/skydivevoice-app.log
        if FileManager.default.fileExists(atPath: "/tmp/skydivevoice-debug-on") { return "/tmp/skydivevoice-app.log" }
        return nil
    }()

    private func log(_ s: String) {
        guard let path = logPath else { return }
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss.SSS"
        let line = "[\(f.string(from: Date()))] \(s)\n"
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: path), let h = FileHandle(forWritingAtPath: path) {
                h.seekToEndOfFile(); h.write(data); h.closeFile()
            } else {
                FileManager.default.createFile(atPath: path, contents: data)
            }
        }
    }

    private func findPython() -> String? {
        let fm = FileManager.default
        let base = fm.homeDirectoryForCurrentUser.path + "/.dsh/dsh-runtimes"
        if let subs = try? fm.contentsOfDirectory(atPath: base) {
            for s in subs.sorted() {
                let p = base + "/" + s + "/dependencies/python/bin/python3"
                if fm.isExecutableFile(atPath: p) { return p }
            }
        }
        if let p = ProcessInfo.processInfo.environment["SKYDIVEVOICE_PYTHON"], fm.isExecutableFile(atPath: p) {
            return p
        }
        return nil
    }

    func start() {
        guard !started else { return }
        started = true
        let t = Thread { [weak self] in self?.runLoop() }
        t.name = "SkydiveVoiceEngine"
        t.qualityOfService = .utility
        t.start()
    }

    /// 主线程调用
    func setPaused(_ paused: Bool) {
        _paused = paused
        if paused { stopSpeaking() }
        onStateChanged?()
    }

    /// 主线程调用
    func stopSpeaking() {
        if let p = speechProcess, p.isRunning { p.terminate() }
        setSpeaking(false)
    }

    private var speechProcess: Process?

    private func setSpeaking(_ value: Bool) {
        if isSpeaking != value {
            isSpeaking = value
            onStateChanged?()
        }
    }

    private func speak(_ text: String) {
        var spoken = text
        if jarvisTone { spoken = jarvisStyled(spoken) }
        if spoken.isEmpty { return }
        lastSpoken = spoken
        log("SPEAK: \(spoken)")
        DispatchQueue.main.async { [weak self] in
            self?.lastSpoken = spoken
            self?.onStateChanged?()
        }

        let p = Process()
        let profile = voiceProfile(voiceID)
        let speed = speedChoices[max(0, min(speedChoices.count - 1, speedIndex))]
        let script = Bundle.main.resourcePath.map { $0 + "/edge_speak.py" }
        let doubaoScript = Bundle.main.resourcePath.map { $0 + "/doubao_speak.py" }
        let doubaoKey = FileManager.default.homeDirectoryForCurrentUser.path
            + "/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
        if let dv = profile.doubaoVoice, let py = findPython(), let script = doubaoScript,
           FileManager.default.isExecutableFile(atPath: py), FileManager.default.fileExists(atPath: script),
           FileManager.default.fileExists(atPath: doubaoKey) {
            let outPath = (tmpDir as NSString).appendingPathComponent("skydivevoice-doubao-\(ProcessInfo.processInfo.processIdentifier).mp3")
            try? FileManager.default.removeItem(atPath: outPath)
            log("  voice=\(profile.id) doubao=\(dv) (stream)")
            p.executableURL = URL(fileURLWithPath: py)
            var a = [script, "--voice", dv, "--text", spoken, "--out", outPath,
                     "--api-key-file", doubaoKey,
                     "--speed", String(format: "%.2f", doubaoRate(speed.edgeRate)),
                     "--pitch", String(pitchHz(profile.edgePitch)),
                     "--fallback-voice", profile.localVoice]
            if jarvisTone {
                a += ["--instruction", "冷静、克制、沉稳，像一位从容的英式管家，语气自然，尾音干净，带一点含蓄的幽默"]
            }
            p.arguments = a
            p.terminationHandler = { [weak self] _ in
                try? FileManager.default.removeItem(atPath: outPath)
                DispatchQueue.main.async { self?.setSpeaking(false) }
            }
        } else if let ev = profile.edgeVoice, let py = findPython(), let script = script,
           FileManager.default.isExecutableFile(atPath: py), FileManager.default.fileExists(atPath: script) {
            let outPath = (tmpDir as NSString).appendingPathComponent("skydivevoice-edge-\(ProcessInfo.processInfo.processIdentifier).mp3")
            try? FileManager.default.removeItem(atPath: outPath)
            log("  voice=\(profile.id) edge=\(ev)")
            p.executableURL = URL(fileURLWithPath: py)
            p.arguments = [script, "--voice", ev, "--rate=\(speed.edgeRate)", "--pitch=\(profile.edgePitch)",
                           "--out", outPath, "--fallback-voice", profile.localVoice, "--text", spoken]
            p.terminationHandler = { [weak self] _ in
                try? FileManager.default.removeItem(atPath: outPath)
                DispatchQueue.main.async { self?.setSpeaking(false) }
            }
        } else {
            log("  voice=\(profile.id) local=\(profile.localVoice)")
            p.executableURL = URL(fileURLWithPath: "/usr/bin/say")
            p.arguments = ["-v", profile.localVoice, "-r", String(speed.localRate), spoken]
            p.terminationHandler = { [weak self] _ in
                DispatchQueue.main.async { self?.setSpeaking(false) }
            }
        }
        speechProcess = p
        DispatchQueue.main.async { [weak self] in self?.setSpeaking(true) }
        do { try p.run() } catch { setSpeaking(false) }
    }

    /// 菜单“试听当前音色”调用（主线程）。
    func preview() {
        speak("语音已切换。现在由我为您播报。")
    }

    private func shouldSpeak(_ text: String) -> Bool {
        let c = canonical(text)
        if c.isEmpty { return false }
        let now = Date()
        recentSpoken.removeAll { now.timeIntervalSince($0.at) > 15 }
        if recentSpoken.contains(where: { $0.text == c }) { return false }
        recentSpoken.append((c, now))
        return true
    }

    private func sampleAllWindows() -> [(CGWindowID, String)] {
        var out: [(CGWindowID, String)] = []
        for w in skydiveOverlayWindows() {
            let path = (tmpDir as NSString).appendingPathComponent("skydivevoice-\(w.number).png")
            if captureWindow(w.number, to: path) {
                let t = canonical(ocrImage(at: path))
                log("win \(w.number): \(t.isEmpty ? "∅" : t)")
                out.append((w.number, t))
            } else {
                log("win \(w.number): capture failed")
            }
            try? FileManager.default.removeItem(atPath: path)
        }
        return out
    }

    private func runLoop() {
        log("engine start settle=\(settle) interval=\(interval) voice=\(voiceID) jarvis=\(jarvisTone)")
        while !stopRequested {
            if _paused { Thread.sleep(forTimeInterval: 0.25); continue }

            // 快速路径：用辅助功能读 Skydive 的 "Working" 状态。
            // Working 期间也每 ~0.5s 抓一次字（提前备好）；Working 一结束就用已经
            // 抓到的文字立刻朗读，不再等一次截图+OCR，也不等 1.2s 稳定期。
            // 无辅助功能权限时退回普通 settle 逻辑。
            let working = skydiveWorkingState()
            if working == true { sawWorking = true }
            var justEndedWorking = false
            if working == false && sawWorking {
                sawWorking = false
                justEndedWorking = true
                fastUntil = Date().addingTimeInterval(3.0)
                log("Working -> done")
            }

            // 注意：不在 Working 结束的瞬间用上一帧“预先抓到的半句话”抢读
            // （实测会漏掉最后半个字）。而是一结束就立刻再抓一帧、等它完整后读。
            let pairs = sampleAllWindows()
            let scanTime = Date()

            for (id, text) in pairs {
                var st = windowStates[id] ?? WindowState(lastSeen: "", lastStable: "", lastChangeAt: scanTime)
                if windowStates[id] == nil, !firstScanDone {
                    // 启动时已存在的窗口：把当时屏幕上的旧内容当基线，不读。
                    st = WindowState(lastSeen: text, lastStable: text, lastChangeAt: scanTime)
                } else if text != st.lastSeen {
                    st.lastSeen = text
                    st.lastChangeAt = scanTime
                }
                // 刚结束时也至少要求稳定 0.15 秒：实测 Working 结束那一帧可能还是
                // “豆包第二轮测试成功。●”这种带生成圆点的半成品，不能立刻念。
                let threshold = scanTime < fastUntil ? 0.15 : settle
                if st.lastSeen != st.lastStable && scanTime.timeIntervalSince(st.lastChangeAt) >= threshold {
                    let delta = newPart(old: st.lastStable, new: st.lastSeen)
                    st.lastStable = st.lastSeen
                    if !delta.isEmpty, shouldSpeak(delta) { speak(delta) }
                }
                windowStates[id] = st
            }
            firstScanDone = true
            // Working 期间 / 刚结束的 3 秒内用更小的轮询间隔，尽快接住新文字。
            let fastNow = working == true || justEndedWorking || scanTime < fastUntil
            Thread.sleep(forTimeInterval: fastNow ? 0.06 : interval)
        }
    }

    func shutdown() {
        stopRequested = true
        stopSpeaking()
    }
}

// MARK: - 菜单栏 UI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var engine: VoiceEngine!
    private var statusLine: NSMenuItem!
    private var pauseItem: NSMenuItem!
    private var stopItem: NSMenuItem!
    private var lastLine: NSMenuItem!
    private var voiceItems: [String: NSMenuItem] = [:]
    private var jarvisItem: NSMenuItem!
    private var speedItems: [Int: NSMenuItem] = [:]

    private let settingsURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
    private let accessibilityURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!

    func applicationDidFinishLaunching(_ notification: Notification) {
        engine = VoiceEngine()
        let defaults = UserDefaults.standard
        if let vid = defaults.string(forKey: "voiceID"), voiceProfiles.contains(where: { $0.id == vid }) {
            engine.voiceID = vid
        }
        if let jt = defaults.object(forKey: "jarvisTone") as? Bool {
            engine.jarvisTone = jt
        }
        if defaults.object(forKey: "speedIndex") != nil {
            let si = defaults.integer(forKey: "speedIndex")
            if speedChoices.indices.contains(si) { engine.speedIndex = si }
        }
        engine.onStateChanged = { [weak self] in self?.refresh() }
        setupStatusItem()
        engine.start()

        let x = CGPreflightScreenCaptureAccess()
        if !x {
            _ = CGRequestScreenCaptureAccess()   // 弹第一次系统授权提示
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in self?.permissionHelp(initial: true) }
        } else if !AXIsProcessTrusted() {
            promptAccessibility()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in self?.permissionHelp(initial: true) }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        engine?.shutdown()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let b = statusItem.button {
            b.image = NSImage(systemSymbolName: "speaker.wave.2.fill", accessibilityDescription: "SkydiveVoice")
            b.image?.isTemplate = true
            b.toolTip = "SkydiveVoice — 朗读 Skydive 的屏幕回复"
        }
        let menu = NSMenu()
        menu.delegate = self

        statusLine = NSMenuItem(title: "正在启动…", action: nil, keyEquivalent: "")
        statusLine.isEnabled = false
        menu.addItem(statusLine)

        lastLine = NSMenuItem(title: "还没朗读", action: nil, keyEquivalent: "")
        lastLine.isEnabled = false
        menu.addItem(lastLine)

        menu.addItem(.separator())

        pauseItem = NSMenuItem(title: "暂停朗读", action: #selector(togglePause), keyEquivalent: "")
        pauseItem.target = self
        menu.addItem(pauseItem)

        stopItem = NSMenuItem(title: "停止这次朗读", action: #selector(stopSpeaking), keyEquivalent: "")
        stopItem.target = self
        menu.addItem(stopItem)

        let voiceMenu = NSMenu(title: "音色")
        for p in voiceProfiles {
            let it = NSMenuItem(title: p.title, action: #selector(selectVoice(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = p.id
            voiceMenu.addItem(it)
            voiceItems[p.id] = it
        }
        voiceMenu.addItem(.separator())
        let previewItem = NSMenuItem(title: "试听当前音色", action: #selector(previewVoice), keyEquivalent: "")
        previewItem.target = self
        voiceMenu.addItem(previewItem)
        jarvisItem = NSMenuItem(title: "贾维斯口吻（先生 / 您）", action: #selector(toggleJarvis), keyEquivalent: "")
        jarvisItem.target = self
        voiceMenu.addItem(jarvisItem)
        let voiceRoot = NSMenuItem(title: "音色", action: nil, keyEquivalent: "")
        voiceRoot.submenu = voiceMenu
        menu.addItem(voiceRoot)

        let speedMenu = NSMenu(title: "语速")
        for (i, c) in speedChoices.enumerated() {
            let it = NSMenuItem(title: c.title, action: #selector(selectSpeed(_:)), keyEquivalent: "")
            it.target = self
            it.tag = i
            speedMenu.addItem(it)
            speedItems[i] = it
        }
        let speedRoot = NSMenuItem(title: "语速", action: nil, keyEquivalent: "")
        speedRoot.submenu = speedMenu
        menu.addItem(speedRoot)

        menu.addItem(.separator())

        let settings = NSMenuItem(title: "打开屏幕录制设置…", action: #selector(openSettings), keyEquivalent: "")
        settings.target = self
        menu.addItem(settings)

        let accessibility = NSMenuItem(title: "打开辅助功能设置…", action: #selector(openAccessibilitySettings), keyEquivalent: "")
        accessibility.target = self
        menu.addItem(accessibility)

        let help = NSMenuItem(title: "使用说明…", action: #selector(showHelp), keyEquivalent: "")
        help.target = self
        menu.addItem(help)

        menu.addItem(.separator())
        let quit = NSMenuItem(title: "退出 SkydiveVoice", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem.menu = menu
        refresh()
    }

    /// 菜单打开前刷新文字（NSMenuDelegate）
    func menuWillOpen(_ menu: NSMenu) {
        refresh()
    }

    private func refresh() {
        guard statusItem != nil else { return }
        let authorized = CGPreflightScreenCaptureAccess()
        if !authorized {
            statusLine.title = "需要“屏幕录制”权限"
        } else if engine.isPaused {
            statusLine.title = "已暂停"
        } else if !AXIsProcessTrusted() {
            statusLine.title = "正在监听（普通模式，可开辅助功能提速）"
        } else {
            statusLine.title = "正在监听 Skydive…（快速模式）"
        }
        pauseItem.title = engine.isPaused ? "继续朗读" : "暂停朗读"
        stopItem.isEnabled = engine.isSpeaking
        lastLine.title = engine.lastSpoken.isEmpty ? "还没朗读" : "最近：\(engine.lastSpoken.prefix(28))"
        for (id, item) in voiceItems { item.state = (id == engine.voiceID) ? .on : .off }
        jarvisItem.state = engine.jarvisTone ? .on : .off
        for (i, item) in speedItems { item.state = (i == engine.speedIndex) ? .on : .off }
        if let b = statusItem.button {
            let name = engine.isPaused ? "speaker.slash.fill" : "speaker.wave.2.fill"
            b.image = NSImage(systemSymbolName: name, accessibilityDescription: "SkydiveVoice")
            b.image?.isTemplate = true
        }
    }

    @objc private func togglePause() {
        engine.setPaused(!engine.isPaused)
        refresh()
    }

    @objc private func stopSpeaking() {
        engine.stopSpeaking()
        refresh()
    }

    @objc private func selectVoice(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String, voiceProfiles.contains(where: { $0.id == id }) else { return }
        engine.voiceID = id
        UserDefaults.standard.set(id, forKey: "voiceID")
        refresh()
        engine.preview()
    }

    @objc private func previewVoice() {
        engine.preview()
    }

    @objc private func toggleJarvis() {
        engine.jarvisTone.toggle()
        UserDefaults.standard.set(engine.jarvisTone, forKey: "jarvisTone")
        refresh()
        engine.preview()
    }

    @objc private func selectSpeed(_ sender: NSMenuItem) {
        let i = sender.tag
        guard speedChoices.indices.contains(i) else { return }
        engine.speedIndex = i
        UserDefaults.standard.set(i, forKey: "speedIndex")
        refresh()
        engine.preview()
    }

    @objc private func openSettings() {
        NSWorkspace.shared.open(settingsURL)
    }

    @objc private func openAccessibilitySettings() {
        NSWorkspace.shared.open(accessibilityURL)
    }

    @objc private func showHelp() {
        permissionHelp(initial: false)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    private func permissionHelp(initial: Bool) {
        let a = NSAlert()
        let screenOK = CGPreflightScreenCaptureAccess()
        let axOK = AXIsProcessTrusted()
        if screenOK && axOK {
            a.messageText = "SkydiveVoice 已开始监听"
            a.informativeText = "每次 Skydive 在屏幕上给出新的文字回复时，会用系统语音念出来。\n\n菜单栏的喇叭图标可以暂停、停止或退出。"
            a.addButton(withTitle: "好")
            NSApp.activate(ignoringOtherApps: true)
            a.runModal()
            refresh()
            return
        }
        if !screenOK {
            a.messageText = "请允许 SkydiveVoice 读取屏幕文字"
            a.informativeText = "它要把 Skydive 浮层上的文字认出来再朗读，所以需要“屏幕录制”权限。\n\n请在打开的 系统设置 → 隐私与安全性 → 屏幕录制 里，打开 SkydiveVoice 的开关，然后退出并重新打开本 App。\n\n这个工具不联网、不保存屏幕内容。"
        } else {
            a.messageText = "再开一个“辅助功能”权限，才能做到零等待"
            a.informativeText = "SkydiveVoice 想读取 Skydive 的“Working”状态，这样它一回答完就立刻朗读，不用再等约 1 秒。\n\n请在打开的 系统设置 → 隐私与安全性 → 辅助功能 里，打开 SkydiveVoice 的开关。\n\n不开也能用，只是仍用普通延迟。"
        }
        a.addButton(withTitle: "打开系统设置")
        a.addButton(withTitle: "稍后")
        NSApp.activate(ignoringOtherApps: true)
        let r = a.runModal()
        if r == .alertFirstButtonReturn {
            NSWorkspace.shared.open(screenOK ? accessibilityURL : settingsURL)
        }
        refresh()
    }

    private func promptAccessibility() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
    }
}

// MARK: - main

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
