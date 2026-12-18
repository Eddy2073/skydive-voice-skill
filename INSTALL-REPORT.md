# SkydiveVoice 安装报告

- 日期：2026-12-17（Asia/Shanghai）
- 状态：**安装完成，最终验收通过**（14:20）
- 适用：macOS 26+ / Apple Silicon 的 OpenAI Skydive 用户
- 本报告记录这台 Mac 上的实际安装过程、最终配置、验证证据和已知限制。
- 本公开仓库**不含**账户截图和原始运行日志；`docs/images/` 是重新裁切、彻底去掉账号区域的教程截图。

## 1. 结论

Skydive 的文字回复现在可以被朗读：

- 菜单栏常驻 App 为 `~/Applications/SkydiveVoice.app`（0.1.0，bundle `com.yasenaimaiti.SkydiveVoice`）。
- 当前音色：**豆包 · 儒雅逸辰**（`voiceID=doubao-yichen`，Seed TTS 3.0，在线流式）。
- 语速：**默认**（`speedIndex=2`，豆包倍率 0.92）。
- 贾维斯口吻：**已关闭**（`jarvisTone=false`）——按用户要求，不再加“先生，”，也不再把“你”改成“您”。
- 豆包 API Key：已创建并保存在用户级 Application Support（**不在此包内**）。
- 两个系统权限：屏幕录制、辅助功能/设备控制和数据访问均已授权；正常启动不再弹窗。
- 最终验收：`14:20:20.306 Working -> done` → `20.456` 抓到完整文字 → `20.649 SPEAK: 测试完成`
  → 流式豆包语音播放；无“先生”、无 OCR 圆点、无重复。

## 2. 本机环境

| 项目 | 值 |
|---|---|
| 机器 | Apple M2，arm64 |
| macOS | 27.0.1（26A434） |
| ChatGPT.app | 26.1212.32238（build 41890） |
| Skydive.app | 26.1214.1002552（build 1002552），位于 `~/.codex/skydive/Skydive.app` |
| SkydiveVoice | 0.1.0（build 1），`~/Applications/SkydiveVoice.app` |
| Swift 编译目标 | `arm64-apple-macos26.0`，`swiftc -O` |
| DSH | 0.3.0-rc.2 |
| Python | 3.12.14（`~/.dsh/dsh-runtimes/dsh-primary-runtime/dependencies/python/bin/python3`） |
| ffplay | 9.0.2（`/opt/homebrew/bin/ffplay`） |

## 3. 最终落盘状态

| 路径 | 说明 |
|---|---|
| `~/Applications/SkydiveVoice.app` | 已安装的菜单栏 App，约 7.9 MB；不含 Dock 图标（LSUIElement） |
| `~/Applications/SkydiveVoice.app/Contents/MacOS/SkydiveVoice` | Swift 可执行文件 |
| `~/Applications/SkydiveVoice.app/Contents/Resources/edge_speak.py` | Edge 神经语音 / 本机 say 旧朗读脚本 |
| `~/Applications/SkydiveVoice.app/Contents/Resources/doubao_speak.py` | 豆包 3.0 流式 TTS 脚本 |
| `~/Applications/SkydiveVoice.app/Contents/Resources/tts/` | 随包的 edge-tts Python 依赖 |
| `~/Library/Application Support/SkydiveVoice/doubao_api_key.txt` | 36 字节，权限 600，目录 700；**内容不写进本报告** |
| `~/Library/Preferences/com.yasenaimaiti.SkydiveVoice.plist` | UserDefaults：音色 / 语速 / 贾维斯开关 |
| `/tmp/skydivevoice-debug-on` | 调试开关标记；**当前已删除** |

`defaults read com.yasenaimaiti.SkydiveVoice` 当前值：

```
speedIndex = 2;
voiceID = "doubao-yichen";
jarvisTone = 0;
```

`defaults read com.openai.sky.dive skydive.launcherInput` 当前值：`voice`（测试后已恢复）。

## 4. 从零安装步骤（可复现）

### 4.1 构建

```sh
cd skydive-voice
swiftc -O -target arm64-apple-macos26.0 -module-cache-path "$PWD/.cache" \
  SkydiveVoiceApp.swift -o SkydiveVoice.app/Contents/MacOS/SkydiveVoice
cp doubao_speak.py SkydiveVoice.app/Contents/Resources/
```

### 4.2 签名并安装

```sh
rm -rf /tmp/SkydiveVoiceNew.app
cp -R SkydiveVoice.app /tmp/SkydiveVoiceNew.app
xattr -cr /tmp/SkydiveVoiceNew.app
codesign --force --deep --sign - --identifier com.yasenaimaiti.SkydiveVoice /tmp/SkydiveVoiceNew.app
codesign --verify --deep --strict /tmp/SkydiveVoiceNew.app
# 先退出旧进程，再覆盖 ~/Applications
cp -R /tmp/SkydiveVoiceNew.app ~/Applications/SkydiveVoice.app
open ~/Applications/SkydiveVoice.app
```

> 这是 **ad-hoc 签名**。每改一次代码重装，macOS 就把 App 当作“新 App”，
> 屏幕录制和辅助功能旧授权失效；安装期间曾多次重装，因此用户连续被要求授权。
> 分享给他人时建议用固定签名（Developer ID + notarize），不要重复走这个坑。
> 分享包 `release/SkydiveVoice-0.1.0.zip` 已在副本上更新两处隐私文案、清除 tts/bin 里的本机绝对路径并重新 ad-hoc 签名；
> 本机已授权的那份仍是原来的 0.1.0 安装（功能代码相同）。

### 4.3 授予两个权限

1. 首次启动：系统弹「屏幕录制」→ 点「打开系统设置」→
   **系统设置 → 隐私与安全性 → 录屏与系统录音 → SkydiveVoice → 开**。
2. 退出并重开 App：再弹「设备控制和数据访问（辅助功能）」→ 开 **SkydiveVoice**。
3. 再退出并重开 App。菜单栏喇叭状态应为：

   > 正在监听 Skydive…（快速模式）

   如果显示「正在监听（普通模式，可开辅助功能提速）」，说明只有屏幕录制；
   如果显示「需要“屏幕录制”权限」，回到第 1 步。
4. 只有授权状态反复坏掉时才重置：
   `tccutil reset ScreenCapture com.yasenaimaiti.SkydiveVoice` 与
   `tccutil reset Accessibility com.yasenaimaiti.SkydiveVoice`，然后从第 1 步重来。

**授权必须由用户亲手在系统设置里点，不能由脚本或 skill 代劳。**
切换权限后 App 的引擎线程可能卡在旧的授权状态，**退出再 `open` 一次**即可。

### 4.4 配豆包（可选，但本机当前使用）

1. Chrome 登录 `console.volcengine.com/speech/new`（本机已实名）。
2. 「语音合成」页点 **API 调用** → STEP1 获取 API Key；本机 key 名 `SkydiveVoice`，
   创建时间 2026-12-17 13:24:30，长度 36。
3. 同一弹窗 STEP2「选择模型并开通」→ 语音合成 3.0 → **开通**。
   开通的是后付费，单价 1.5 元/万字符，并发默认 10。
4. 新用户免费体验额度 20,000 字符 / 6 个月。本机测试用了约 100 字后，
   语音合成页刷新显示 **1.99 万字**。
5. Key 保存到 `~/Library/Application Support/SkydiveVoice/doubao_api_key.txt`，权限 600。
6. 菜单栏喇叭 → 音色 → 豆包 · 儒雅逸辰（或儒雅青年）。

豆包 API（新控制台）：`POST https://voice.cn-beijing.volces.com/api/v3/text-to-speech/{voice_id}/streaming`，
`X-Api-Key` 头，body 含 `model_id=doubao-seed-tts-3.0`；响应是 JSONL，`audio` 事件是 base64 mp3。
`voice_settings` 里可放 `speed`、`pitch`、`instructions`。**不要传 `language_code: zh-CN`**
（该区域会报 `Unsupported language_code "zh-CN"`），留空自动识别。

### 4.5 选择音色/语速

均可在菜单栏喇叭图标中点击，自动写入 UserDefaults 并试听：

- 音色：豆包 · 儒雅逸辰 / 豆包 · 儒雅青年 / 云希 / 云扬 / 云健 / 晓晓 / 婷婷 / Eddy
- 语速：很慢 / 慢 / 默认 / 快 / 很快
- 贾维斯口吻：当前关。开启才加“先生，”、你→您、感叹号→句号。

## 5. 经验证的时间线

| 时间 | 事件 |
|---|---|
| 12:24 | 菜单栏版第一次跑通：OCR 抓到「第八次语音播报测试」，`say` 朗读 |
| 12:34 | 用 Skydive 的 AX `Working` 状态做快速路径，Working→SPEAK 约 0.5 s |
| 12:45–12:48 | 加音色（Edge/本地）与语速五档；用户选过云希、晓晓、Eddy |
| 12:58 | 预取文字版：Working 期间就抓字；修掉抢读半句 / 新句前导标点；约 0.27 s |
| 13:24 | 火山引擎创建 API Key `SkydiveVoice`，开通语音合成 3.0；免费额度 20,000 字 |
| 13:34 | 第一次豆包版验收：`25.645 Working -> done` → `28.045` 文字 → `28.259 SPEAK: 先生，豆包语音接入成功。`，0.21 s 到 SPEAK；但 Working 结束 → 文字出现本身隔了约 2 s |
| 13:57 | 发现 OCR 残句：`豆包第二轮测试成功。●`（生成中的圆点）被念出 → 修 `canonical()` 剥 `●•·…`，并把刚结束的稳定门槛从 0 设为 0.15 s |
| 13:58–14:19 | 重新安装 + 重新授权、按用户要求关掉 `jarvisTone`；14:19 两次 Skydive Working 结束后没给回复（窗口也没有），重发才成功 |
| 14:20 | **最终验收通过**：`20.306 Working -> done` → `20.456 测试完成` → `20.649 SPEAK: 测试完成` → 豆包流式播放；无“先生”、无圆点。Working 结束→SPEAK 0.343 s |
| 14:20 | 恢复 `skydive.launcherInput=voice`，隐藏浮层，关闭调试日志，重启 App；无权限弹窗 |

## 6. 验收证据

14:20 那一轮的关键日志（脱敏摘录；账户截图和原始运行日志不随公开仓库发布）：

```
[14:20:20.306] Working -> done
[14:20:20.456] win 12611: 测试完成
[14:20:20.648] win 12611: 测试完成
[14:20:20.649] SPEAK: 测试完成
[14:20:20.650]   voice=doubao-yichen doubao=multi_male_ruyayichen_v3_uranus_bigtts (stream)
```

- 从 Working 结束到开始 SPEAK：0.343 s
- 从文字出现到 SPEAK：0.193 s
- 豆包脚本单独计时：从进程启动到第一段音频约 0.52 s（短句）
- 无“先生”，因为 `jarvisTone=false`；无 `●`，因为新 canonical 与 0.15 s 稳定门槛

此前 13:57 的 bug 现场（脱敏摘录）：

```
[13:57:13.466] win 12029: 豆包第二轮测试成功。●
[13:57:13.466] SPEAK: 先生，豆包第二轮测试成功。●。
```

## 7. 组件说明

- **App**：菜单栏 NSStatusItem；无 Dock 图标；轮询 Skydive 浮层（`layer 102`）窗口。
  先看 AX 的 `Working` 状态 → Working 期间提前 OCR → 结束后等稳定（0.15 s）读新增文字。
- **OCR**：macOS Vision（`VNRecognizeTextRequest`，中文准确），规范化时去空白、去句末标点（含 `●`）。
- **去重**：`newPart()` 做前后缀差分，防止双屏/旧气泡叠加重复；`shouldSpeak` 15 秒内同文去重。
- **TTS**：
  - 豆包（当前）：`doubao_speak.py` 用 `X-Api-Key` 请求 Seed TTS 3.0 流式接口，JSONL 的 audio
    片段边到边喂 `ffplay -i pipe:0`；失败退回 `/usr/bin/say`。`instructions` 只在 jarvisTone 时发送。
  - Edge（旧）：`edge_speak.py` 用本地 edge-tts 依赖包合成，再 `afplay`，约多 1–1.5 s；
  - 本机：`/usr/bin/say`，离线最快。
- **生命周期**：菜单有暂停/继续、停止这次朗读、退出；停止会 `terminate()` Python，Python 的
  SIGTERM handler 会杀掉 ffplay。
- 源码在 `source/`，与已安装版本功能一致（分享包 Info 里两处隐私提示文字已更新为如实说明在线 TTS）。

## 8. 已知限制 / 未覆盖

- 依赖 **Skydive 未公开的浮层布局与文字位置**；Skydive/ChatGPT 更新可能让 OCR 错位或读不到。
- Skydive 偶发：`Working` 结束后**没有回复窗口**（14:19 遇到两次，重发成功）。不是本工具造成。
- Working 结束 → 屏幕出字的时间不稳定（13:34 约 2 s，14:20 约 0.15 s）；这是 Skydive 本身的节奏。
- 只验证了本机主屏 1470×956 + 第二屏的环境历史用例；本轮最终验收只用了主屏浮层 12611。
- 没有做数小时长时间运行、睡眠唤醒、多用户切换、Skydive 升级后的回归。
- 分享包的 Info 文字修改后只在临时副本上重签过；**本机安装仍是原 0.1.0（旧隐私文案）**，未重装，避免再触发授权。
- 没有 Developer ID / notarization。别人打开时可能要在“隐私与安全性”里手动允许。
- 在线 TTS 依赖网络与 API Key；豆包 key 或额度用完会静默退回本机 `Tingting`。
- 屏幕录制权限范围大；请用户自行判断是否接受。

## 9. 卸载

```sh
pkill -f 'SkydiveVoice.app/Contents/MacOS/SkydiveVoice' || true
rm -rf "$HOME/Applications/SkydiveVoice.app"
defaults delete com.yasenaimaiti.SkydiveVoice
rm -rf "$HOME/Library/Application Support/SkydiveVoice"
rm -f /tmp/skydivevoice-debug-on /tmp/skydivevoice-app.log
```

然后去系统设置移除两个权限里的 SkydiveVoice 条目。豆包 API Key 可在控制台「API Key 管理」里停用。

## 10. 校验值

| 文件 | SHA-256 |
|---|---|
| `release/SkydiveVoice-0.1.0.zip` | `8f6115821c9c05ddabd79990dd3c88bbfbe41a282a403ce682b291b25592da73` |
| `source/SkydiveVoiceApp.swift` | `6273e373a7dfaa2468c60da87ed83e6115f673e7b56f55b066d3ad6be3ab6e3f` |
| `source/doubao_speak.py` | `84355b9ddcce28012524f8a9f6ffabf585f5e4f36da87ff7ede7e1043e687e14` |
| `source/edge_speak.py` | `62e775eaee177b06bffecb45b57d753aa9cb3ca59c0532ae6152a7b7e8252559` |
| `source/Info.plist` | `a584851b7c9f4afef88b2c21b2a30048b7282d6e8f2173ce1b12e26d20716bd3` |
| 已安装可执行文件（经 ad-hoc 签名） | `c042ac6bb054bf48ceb1e8bf8383bdba968bcc19106e89cc454dab7c68447d10` |
| 分享包可执行文件（Info 改后重签） | `147ba7f77b356e4bd8828a4051b459cc7337f8f1d30783fdaf123f7a32c12d95` |
