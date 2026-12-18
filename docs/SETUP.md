# SkydiveVoice 图文安装教程

给 macOS 上使用 OpenAI Skydive 的人：让 Skydive 显示在屏幕上的回复被朗读出来。
这份教程同时给**人**和 **AI** 看——每张截图下面都有文字步骤和图片说明；不读图也能照做。

> 界面截图来自 macOS 27.0.1（Apple Silicon）的主屏幕，账号头像、侧边栏和登录信息已经裁掉。
> 你的系统版本/语言不同，按钮文字可能略有差异。

## 你会得到什么

- 菜单栏多一个 **SkydiveVoice** 菜单项；
- Skydive 的回复在浮层里出现后，约 0.3–1 秒开始朗读（语音合成还需一点时间）；
- 可以选音色、语速、暂停/停止；可以接**豆包神经语音**，也可以完全用本机语音（离线）。

两种用法：

| 用法 | 需要什么 | 建议 |
|---|---|---|
| **本机音色**（婷婷 / Eddy） | 只需两个系统权限 | 第一次装好先这样试 |
| **豆包 · 儒雅逸辰 / 儒雅青年** | 两个系统权限 + 火山引擎账号、自己的 API Key | 声音更像人，在线流式；有 2 万字免费额度 |

---

## 1. 开始之前

- Apple Silicon Mac（本包是 arm64），**macOS 26 或更新**；
- 已安装并登录 **OpenAI Skydive**；
- 两个权限要你亲手在系统设置里打开：**屏幕录制**、**辅助功能**（macOS 27 里叫「设备控制和数据访问」）；
- 朗读依赖本机 Python：App 会自动找 DSH 的 Python 3.12 运行时
  `~/.dsh/dsh-runtimes/*/dependencies/python/bin/python3`。
  没用 DSH 的话，可设 `SKYDIVEVOICE_PYTHON=/path/to/python3`
  （例如 `launchctl setenv SKYDIVEVOICE_PYTHON /opt/homebrew/bin/python3` 后重开 App）；
- 豆包流式播需要 `/opt/homebrew/bin/ffplay`（ffmpeg）；没有它也能用，只是下载完整 mp3 才播。
- 只想先离线试用：跳过第 6 步，在菜单里选「婷婷（本机）」或「Eddy（本机）」。

---

## 2. 安装 App

在仓库目录里（能看到 `SKILL.md` 的那一层）执行：

```sh
bash scripts/install.sh
```

它会：

1. 把 `release/SkydiveVoice-0.1.0.zip` 里的 `SkydiveVoice.app` 放进 `~/Applications/`；
2. 清除 quarantine 标记；打开 App。

手工做法：解压 `release/SkydiveVoice-0.1.0.zip` → 把 `SkydiveVoice.app` 拖进“应用程序”；
或在终端：

```sh
ditto -x -k release/SkydiveVoice-0.1.0.zip /tmp/sv-install
mkdir -p ~/Applications
cp -R /tmp/sv-install/SkydiveVoice.app ~/Applications/
xattr -dr com.apple.quarantine ~/Applications/SkydiveVoice.app
open ~/Applications/SkydiveVoice.app
```

安装后菜单栏最上方右侧会出现一个 SkydiveVoice 菜单项。它可能是一个喇叭（或类似双箭头）样式，
**点一下**会展开菜单。

![主屏顶部菜单栏的截图；橙色框标出 SkydiveVoice 的菜单项，周围是 Wi-Fi、电池、日期等系统图标](images/01_menu_bar.png)

> 截图说明：橙色框里的就是 SkydiveVoice 菜单项。菜单栏图标太多时，系统可能把部分图标排到附近；
> 也可以从「系统设置 → 菜单栏」里检查。

---

## 3. 授予「屏幕录制」权限

这是必需的：SkydiveVoice 要截屏识别 Skydive 的浮层文字。

1. 第一次打开会弹出系统提示；点「打开系统设置」。
2. 也可以手动打开：**系统设置 → 隐私与安全性 → 录屏与系统录音**。
3. 找到 **SkydiveVoice**，打开它那一行的开关。
4. **退出 SkydiveVoice 再打开一次**（菜单里点「退出 SkydiveVoice」，或 `kill` 后 `open`）。

![系统设置「录屏与系统录音」页面；橙色框圈出了 SkydiveVoice 那一行和它的蓝色已开开关](images/02_screen_recording_permission.png)

> 图里的蓝色表示已开启；灰色表示关闭。其他 App 不用改。
> 如果你的系统里页面名字略有不同，搜索「屏幕录制」即可。

---

## 4. 授予「辅助功能」权限

它让 SkydiveVoice 读取 Skydive 的 `Working` 状态，才能做到“回复刚出现就念”而不用等一秒。

1. **系统设置 → 隐私与安全性 → 设备控制和数据访问**（老版本叫「辅助功能」）。
2. 打开 **SkydiveVoice** 的开关。
3. 再次退出并重开 App。

![系统设置「设备控制和数据访问」页面；橙色框圈出了 SkydiveVoice 那一行和它已开启的开关](images/03_accessibility_permission.png)

> 页面顶部会提示：获得此权限的 App 可以查看屏幕、控制 Mac 上的 App 等。
> 这是这个功能必需的能力；不授权也能用，但会退回普通模式，约慢 1 秒。

**完成标志：** 打开菜单栏的 SkydiveVoice 菜单，第一行应显示

> 正在监听 Skydive…（快速模式）

如果显示「正在监听（普通模式，可开辅助功能提速）」，说明辅助功能还没生效（通常是没重启 App）
或没打开。如果显示「需要“屏幕录制”权限」，回到第 3 步。

> 不要一有问题就 `tccutil reset`——只有授权真的反复失效才用：

```sh
tccutil reset ScreenCapture com.yasenaimaiti.SkydiveVoice
tccutil reset Accessibility com.yasenaimaiti.SkydiveVoice
```

注意：每重新安装一次 ad-hoc 签名的 App，系统会认为它“换了一个 App”，这两个权限会再次要求授权。
**授权一次后别重复安装。**

---

## 5. 先验收：让本机语音读一句

先确认整条链路能跑，再折腾豆包。

1. Skydive 切到文字输入：按 `⌘D`（Typing），或者：

   ```sh
   defaults write com.openai.sky.dive skydive.launcherInput text
   ```

2. 在 Skydive 的 Control computer 里输入：

   > 请只回复：测试完成。

3. 等 Skydive 回答完，菜单栏的菜单里「最近：」应变成「最近：测试完成」，并听见朗读。

如果没声音：确认系统音量；在菜单里点「试听当前音色」；确认菜单状态是「快速模式」或「普通模式」。

菜单里可以做的事：

| 菜单项 | 作用 |
|---|---|
| 正在监听 Skydive…（快速模式） | 状态行，不用点 |
| 最近：… | 上一次朗读的文字 |
| 暂停朗读 / 继续朗读 | 暂停监听（也会停掉当前朗读） |
| 停止这次朗读 | 只停当前这句 |
| 音色 → 豆包 · 儒雅逸辰 / 儒雅青年 / 云希 / 云扬 / 云健 / 晓晓 / 婷婷 / Eddy | 选择音色，选择后会试听 |
| 语速 → 很慢 / 慢 / 默认 / 快 / 很快 | 选择后会试听 |
| 音色 → 试听当前音色 | 试听一句 |
| 音色 → 贾维斯口吻 | 开启时加“先生，”并把“你”改成“您”；本机当前默认关闭 |
| 退出 SkydiveVoice | 退出 |

验收完把输入方式恢复为语音：

```sh
defaults write com.openai.sky.dive skydive.launcherInput voice
```

---

## 6. 豆包语音（可选）

想让声音更好听，可以用火山引擎「豆包语音合成 3.0」。它是**按量计费**，新用户有免费体验额度。
没有豆包也能用，跳过这一节即可。

### 6.1 开通并拿 API Key

1. 登录 `https://console.volcengine.com/speech/new`，进入**豆包语音** → **语音合成**。
2. 点页面右上角的 **API 调用**。

![豆包语音「语音合成」页面的截图；橙色框圈出右上角的「API 调用」按钮，旁边能看到免费额度和 Doubao-TTS 3.0](images/04_doubao_tts_page.png)

3. 在弹出的「快捷 API 接入」里，**STEP1 获取 API Key**：点「创建 API Key」，给它起个名字（例如 SkydiveVoice），
   复制生成的一串 key。
4. 在同一窗口的 **STEP2 选择模型并开通**：模型选「语音合成 3.0」→ 点「开通」。
   开通的是后付费：1.5 元 / 万字符，默认 10 并发；**先用免费额度**，用完后才按量计费。

![豆包语音的「快捷 API 接入」窗口；STEP1 已展开，表格里 API Key 一列被星号遮住，只剩名称和创建时间](images/05_doubao_api_step1.png)

> 截图里的 API Key 只显示星号。**不要**把真实 key 发到聊天、截图或提交到 Git。
> API Key 的名字「SkydiveVoice」只是你给它的备注，不是密钥本身。

### 6.2 把 key 存到本机

在终端里（复制好 key 之后）：

```sh
umask 077
mkdir -p "$HOME/Library/Application Support/SkydiveVoice"
chmod 700 "$HOME/Library/Application Support/SkydiveVoice"
pbpaste > "$HOME/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
chmod 600 "$HOME/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
```

然后在菜单栏喇叭 →「音色」里选 **豆包 · 儒雅逸辰**（或 **儒雅青年**）。

- 免费体验额度：20,000 字符 / 6 个月；本机测试几次后还剩约 1.9 万字。
- 用完后按 1.5 元/万字符，无月费；即使不常使用也大概每月几块钱。
- 如果在「API 接入」里选语言代码，**不要传 `zh-CN`**（该区域会报 `Unsupported language_code`）；代码留空即可。
- 没有 key 或网络错误：豆包音色会自动退回/使用本机 `say` 音色（不会没声音）。

---

## 7. 排错

先运行只读检查脚本：

```sh
bash scripts/doctor.sh
```

它会列出 App 版本、进程状态、UserDefaults、key 文件权限、Python/ffplay 路径，不会打印 key 内容。

| 现象 | 最可能的原因 / 处理 |
|---|---|
| 菜单第一行是「普通模式」 | 辅助功能没开或没重启 App；见第 4 步 |
| 菜单第一行是「需要“屏幕录制”权限」 | 打开屏幕录制开关后退出重开 App |
| 完全没声音 | 检查系统音量；点「音色 → 试听当前音色」；再看是否打开了「暂停朗读」 |
| 有「最近：…」但没声音 | 试听一下；若也没声，确认选择的是本机音色或 key 路径正确 |
| Skydive 显示 Working 结束，但没回复窗口 | Skydive 偶发；重发一次，这不是 SkydiveVoice 的问题 |
| 读出来的字带 `●` 或半句 | 旧版本问题；当前版本会剥掉句末 `●` 并至少等 0.15 秒稳定。不要安装旧包 |
| 声音慢 | 本机音色最快；豆包约 0.5 秒首段；Edge 云语音约多 1–1.5 秒。也可以看 Skydive 自己显示文字的速度 |
| 豆包不出声 | key 文件是否存在且 600；额度是否用完；看菜单是否切到豆包音色 |

**调试日志**（用完要关）：

```sh
touch /tmp/skydivevoice-debug-on
# 菜单里退出并重开 SkydiveVoice
tail -f /tmp/skydivevoice-app.log
# 验收完关掉：
rm -f /tmp/skydivevoice-debug-on
```

看到 `Working -> done` → `win ...: 文字` → `SPEAK: 文字` → `voice=... (stream)` 就表示链路正常。

---

## 8. 隐私与卸载

- 屏幕录制权限能看到整个屏幕；SkydiveVoice 只抓 Skydive 的回复浮层，并把识别文字发给**你选择的** TTS：
  本机 `say` 不出本机；豆包发火山引擎；Edge 发微软。
- API Key 存在 `~/Library/Application Support/SkydiveVoice/doubao_api_key.txt`（600），不在仓库里。
- 卸载：

```sh
bash scripts/uninstall.sh
```

然后到「系统设置 → 隐私与安全性」把 SkydiveVoice 在「录屏与系统录音」和「设备控制和数据访问」里的条目移除。
