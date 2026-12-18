---
name: skydive-voice
description: 在 macOS 上安装、配置或排查 SkydiveVoice——把 OpenAI Skydive 浮层里的新回复用屏幕 OCR 读出来，再通过豆包 Seed TTS 3.0、Edge 神经语音或本机语音朗读。用户说想给 Skydive 加语音播报、安装 SkydiveVoice，或遇到“Skydive 不念了 / 权限 / 延迟 / 音色”时使用。
---

# SkydiveVoice

SkydiveVoice 是一个**常驻菜单栏的独立 macOS App**：它截屏识别 OpenAI Skydive 的回复浮层，
只念新出现的文字，不修改 Skydive。

这个 skill 是**安装、配置、验收和排错手册**。真正负责持续监听的是
`~/Applications/SkydiveVoice.app`，不是 skill 本身。

人类用户的第一入口是 **`docs/SETUP.md` 图文安装教程**（10 张脱敏截图 + 1 张终端示意 + 每步文字）。
`INSTALL-REPORT.md` 是本机实际安装、权限、密钥和验收结果的完整记录。

**公开仓库不含账户截图和原始运行日志。** 这些只保存在本机；`docs/images/` 和报告里只有
重新裁切、去掉账号区域之后的教程截图与脱敏文字摘录。

## 硬约束

- 仅支持 macOS 26+（本包为 arm64，Apple Silicon）。未在 Intel 上测试。
- 需要用户**亲手**在系统设置里打开两个权限：**屏幕录制** 和 **辅助功能**
  （在 macOS 27 上页面叫「设备控制和数据访问」）。不要绕过、不要谎称已授权。
- 只读取 **Skydive 自己的浮层**（`layer 102` 窗口）。Skydive 改版后可能失效。
- 屏幕录制权限是整屏的；识别出的文字会发给你选的 TTS 服务：
  - 本机 `say` 音色：不出本机；
  - 豆包：发到火山引擎，用其 API Key；
  - Edge 神经语音：发到微软的免费 Edge 接口。
- **不要把任何人的豆包 API Key 写进 skill、日志、截图或聊天。** 每个用户申请自己的 key，
  只存在 `~/Library/Application Support/SkydiveVoice/doubao_api_key.txt`（chmod 600）。
- 改代码后重装会改变 ad-hoc 签名 → macOS 会当新 App，屏幕录制/辅助功能授权会失效并重新弹窗。
  准备分享时请用稳定签名，不要在给用户授权后反复重装。

## 包内容

```
SKILL.md
INSTALL-REPORT.md                 # 本机完整安装与验收报告
README.md
docs/SETUP.md                     # 图文教程（人 + AI 同一版）
docs/images/                      # 10 张已脱敏截图 + 1 张终端示意
scripts/install.sh                # 解压 release zip 到 ~/Applications 并打开
scripts/doctor.sh                 # 检查安装、版本、进程、配置、Key 权限
release/SkydiveVoice-0.1.0.zip    # 已签名 App（分享版，Info 隐私文案已修正）
source/SkydiveVoiceApp.swift      # Swift 菜单栏 App 源码
source/doubao_speak.py            # 豆包 3.0 流式 TTS（JSONL → ffplay）
source/edge_speak.py              # Edge TTS + 本机 say 的旧朗读器
source/Info.plist                 # 分享版 Info.plist
```

## 安装

1. 前置：一台 Apple Silicon Mac、macOS 26+、Skydive 已安装并登录；
   朗读需要 Python（App 会先找 DSH 的 Python 3.12 运行时
   `~/.dsh/dsh-runtimes/*/dependencies/python/bin/python3`，也可用环境变量
   `SKYDIVEVOICE_PYTHON` 指定）。豆包要流式播还需要 `/opt/homebrew/bin/ffplay`
   （ffmpeg）；没有 ffplay 时会退回下载完整 mp3 后用 `afplay`。
2. 解压安装（会关掉旧进程）：

   ```sh
   bash scripts/install.sh
   ```

   或手工：把 `release/SkydiveVoice-0.1.0.zip` 解压出 `SkydiveVoice.app`，放进
   `~/Applications/`，执行 `xattr -dr com.apple.quarantine ~/Applications/SkydiveVoice.app`，
   再 `open ~/Applications/SkydiveVoice.app`。
3. 首次启动会弹出「屏幕录制」授权。到
   **系统设置 → 隐私与安全性 → 录屏与系统录音 → SkydiveVoice → 打开**。
4. 打开后 App 会再提示「辅助功能」授权。到
   **系统设置 → 隐私与安全性 → 设备控制和数据访问 → SkydiveVoice → 打开**。
5. 两次授权后，在菜单栏点喇叭图标看状态：
   - 「正在监听 Skydive…（快速模式）」= 两权限齐了；
   - 「正在监听（普通模式，可开辅助功能提速）」= 只有屏幕录制，普通模式仍能念，慢约 1 秒；
   - 「需要“屏幕录制”权限」= 屏幕录制还没生效，退出重开 App。
6. 现在可以发一条测试 prompt（见「验收」）。

> 授权不生效时，先退出 App 再 `open` 一次；不要默认 `tccutil reset`。
> 只有反复授权坏掉时才清：`tccutil reset ScreenCapture com.yasenaimaiti.SkydiveVoice`
> 与 `tccutil reset Accessibility com.yasenaimaiti.SkydiveVoice`，然后回到第 3 步。

## 配置

菜单栏喇叭图标里可以改：**音色 / 语速 / 贾维斯口吻 / 暂停 / 停止 / 试听**。选择会记进
`UserDefaults`（domain `com.yasenaimaiti.SkydiveVoice`）。

| 键 | 当前本机值 | 说明 |
|---|---:|---|
| `voiceID` | `doubao-yichen` | 豆包 · 儒雅逸辰（在线 · 情感） |
| `speedIndex` | `2` | 0 很慢 / 1 慢 / 2 默认 / 3 快 / 4 很快 |
| `jarvisTone` | `false` | 用户已要求关掉“先生”称呼；开时会加“先生，/你→您” |

其他可选音色：豆包 · 儒雅青年（`doubao-qingnian`）、云希 / 云扬 / 云健 / 晓晓（Edge 在线）、
婷婷 / Eddy（本机离线）。

**豆包音色（可选，需要自己的火山引擎账号）**：

1. 登录 `console.volcengine.com/speech` → 默认项目 → 语音合成；
2. 领新用户体验额度（20,000 字符 / 6 个月），开通「语音合成 3.0」；
3. 点击「API 调用」→ STEP1 获取 API Key，创建自己的 key；
4. 保存到本机（不要把输出贴到聊天或文件里）：

   ```sh
   mkdir -p "$HOME/Library/Application Support/SkydiveVoice"
   chmod 700 "$HOME/Library/Application Support/SkydiveVoice"
   # 用编辑器或 read -s 把 key 写进下面这个文件；不要 echo 到终端历史
   chmod 600 "$HOME/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
   ```

5. 菜单「音色」里选一个豆包音色。Key 文件不存在时豆包音色会退回本机 `Tingting`。

豆包价格（2026-12-17 官方页）：1.5 元 / 万字符，无月费；20 万字资源包 29.4 元 / 年；
免费额度耗量后才会按量计费。**语言码不要传 `zh-CN`**（会报 Unsupported），留空自动识别。

## 验收

把 Skydive 切到 **Typing**（`⌘D`，或临时 `defaults write com.openai.sky.dive skydive.launcherInput text`）
然后输入：

> 请只回复：测试完成。

预期：约 1 秒内出现回复，菜单栏状态正常。快速路径日志会长这样：

```
[14:20:20.306] Working -> done
[14:20:20.456] win 12611: 测试完成
[14:20:20.649] SPEAK: 测试完成
[14:20:20.650]   voice=doubao-yichen doubao=multi_male_ruyayichen_v3_uranus_bigtts (stream)
```

打开日志的办法：`touch /tmp/skydivevoice-debug-on` → 退出并重开 App → 看
`/tmp/skydivevoice-app.log`。验收完 `rm /tmp/skydivevoice-debug-on` 并重启；
把 `skydive.launcherInput` 恢复为 `voice`。

要自己排查：跑 `bash scripts/doctor.sh`；或检查菜单栏状态。

## 已知坑

- **Working 结束后可能没有回复/窗口**：14:19 出现过两次；重发一次就好。不是 TTS 的问题。
- **OCR 会读成生成中的圆点**：旧版曾在 Working 结束那一帧念「…测试成功。●」。
  现在 `canonical()` 会把 `●•·…` 当句末标点剥掉，并且要求至少稳定 0.15 秒才朗读；
  **不要再把阈值改回 0**。
- **延迟的归属**：13:34 的样本里 Working 结束后约 2 秒 Skydive 才显示文字；14:20 降到 0.15 秒。
  那是 Skydive 本身的节奏。TTS 侧实测：文字出现 → SPEAK 0.2 秒，豆包首段音频约 0.5 秒。
- **API Key 失败/断网**会静默退回本机 `say`，所以“没声”不是唯一失败表现。
- **重装后权限失效**是 ad-hoc 签名的正常现象；授权一次后别再重装。
- 不能改动/读取 Skydive 内部数据；只读浮层。

## 卸载

```sh
pkill -f 'SkydiveVoice.app/Contents/MacOS/SkydiveVoice' || true
rm -rf "$HOME/Applications/SkydiveVoice.app"
defaults delete com.yasenaimaiti.SkydiveVoice
rm -rf "$HOME/Library/Application Support/SkydiveVoice"
```

到系统设置的「录屏与系统录音」「设备控制和数据访问」里移除 SkydiveVoice 的残留项即可。
