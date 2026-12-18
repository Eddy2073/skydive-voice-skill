# SkydiveVoice 全流程安装教程（从零开始）

这份教程写给：**以前只用过 DeepSeek 网页版、豆包 App，第一次接触 Codex 的人。**

不需要会编程。你会用到：浏览器、Finder、系统设置，和在“终端”里粘贴两次命令。
教程里每个关键界面都配了**截图 + 文字**；不读图，照着文字也能完成。
（共 10 张真实截图 + 1 张明确标注的「终端示意」。）

> 文中的 **Codex** 指 OpenAI 桌面端里那个能操作电脑的助手（界面里有时写 **Skydive** 或 `Control computer`）。
> 截图来自 macOS 27.0.1；你的系统版本、语言不同时，按钮文字可能略有差异。
> 截图里的账号头像、侧边栏和登录信息都裁掉了。

---

## 先说清楚：这是什么，不是什么

SkydiveVoice 是**菜单栏里的一个小喇叭**。Codex 把回复显示在屏幕上时，它会把文字认出来并读给你听。

- 不改 Codex，不替你点按钮；
- 不用先学 API、编程、GitHub 账号；
- **只想先听个响**：只用 Mac 自带的「婷婷」声音，完全不用注册任何网站；
- **想要更像“贾维斯”的声音**（可选，第 8 步）：再接豆包的语音服务。豆包有免费额度。

**总共 8 步：**

1. 下载一个压缩包
2. 解压它
3. 在终端粘贴一条命令
4. 开「屏幕录制」权限
5. 开「辅助功能」权限
6. 在 Codex 里说一句话，验收
7. 选音色和语速
8. （可选）配豆包音色，然后日常使用／卸载

---

## 1. 从 GitHub 下载

用 Chrome 打开：

**https://github.com/Eddy2073/skydive-voice-skill**

这个页面就是在 GitHub 上放本工具的地方，**公开的，不用登录也能下载**。

页面右上方有一个绿色的 **Code** 按钮。用鼠标点它，会出现一个菜单，里面最后一项是 **Download ZIP**。

![GitHub 仓库页面；橙框标出绿色 Code 按钮和菜单里的 Download ZIP](images/06_github_download_zip.png)

- 截图说明：绿色按钮 `Code` 打开菜单 → 点击 `Download ZIP`。
- 下载会保存到「下载 / Downloads」文件夹，名字是 `skydive-voice-skill-main.zip`。
- Chrome 可能问“是否允许下载多个文件”；这个 ZIP 是正常文件，允许即可。

---

## 2. 解压压缩包

1. 点屏幕底部**程序坞里的 Finder 笑脸图标**（蓝白的脸）。
2. 左边栏点「下载 / Downloads」。
3. 找到刚下载的 `skydive-voice-skill-main.zip`，**双击它**。

解压出来一个文件夹，名字是 `skydive-voice-skill-main`。点进去，你会看到这些文件：

![Finder 里的 Skill 文件夹；列出了 docs、release、scripts、source 等文件夹和 README/SKILL.md](images/07_finder_folder.png)

- 截图说明：能看到 `docs`、`scripts`、`release`、`source` 这几个文件夹和 `SKILL.md`，就对了。
- 如果 Mac 自动帮你建了一个名字一样的文件夹，里面还有一层同名文件夹——没关系，记住真正**能看到 `scripts` 文件夹的那一层**在哪里。
- 如果双击是给别的压缩软件打开、不是解压成文件夹，可以右键 → 打开方式 → 系统自带的“归档实用工具”。

---

## 3. 打开终端，粘贴一条安装命令

**终端**是 Mac 自带的一个黑色窗口，用来执行命令。不需要懂它，跟着做。

1. 同时按键盘上的 **`Command ⌘` + `空格`**。屏幕中间会出现一个搜索框（聚焦搜索）。
2. 输入 **终端**（如果系统是英文就输入 `Terminal`），按 **回车**。

现在你看到一个窗口，里面可能有一两行英文和你名字的命令提示符。这就是终端。

把下面两行**依次**粘贴进终端，每粘贴一行按一次回车：

```sh
cd ~/Downloads/skydive-voice-skill-main
bash scripts/install.sh
```

![终端操作示意：黑色终端窗口里的两行命令 cd 与 bash scripts/install.sh](images/11_terminal_illustration.png)

（这是示意，不是截图；每台 Mac 的提示符名字不一样。）

> 如果你的文件夹不是这个位置：在终端里先输入 `cd `（**注意后面有一个空格**），
> 然后把第 2 步那个能看到 `scripts` 的文件夹**从 Finder 拖进终端窗口**，松手，再按回车。
> 然后输入第二行 `bash scripts/install.sh`，再按回车。

你会看到几行文字，App 会自动打开。这个脚本做的事只有：把 `SkydiveVoice.app` 复制到你的
「应用程序」文件夹，然后打开它。

- 如果终端问“Terminal 想访问你的下载文件夹”之类 → 点「好 / 允许」。
- 如果提示 `Operation not permitted` 或 `No such file or directory`：看本文最后的「排错」。
- 装好后，终端窗口可以按 `Command ⌘` + `Q` 关掉。

---

## 4. 允许「屏幕录制」

现在看屏幕**最上方**的菜单栏右侧（Wi-Fi、电池、日期那一排）。多了一个 SkydiveVoice 的小图标。
它看起来像一个喇叭／双箭头，点它会弹出一个菜单。

![主屏顶部菜单栏截图；橙色框标出 SkydiveVoice 的菜单位置](images/01_menu_bar.png)

第一次打开 App 时，它也会弹一个对话框。点 **「打开系统设置」**；然后：

1. 系统设置左边点 **隐私与安全性**，再点 **录屏与系统录音**。
2. 在列表里找到 **SkydiveVoice**，把它的开关打开（开关变成蓝色）。
   - 系统可能让你输入 Mac 密码或按指纹，这是正常的。
3. 点菜单栏的 SkydiveVoice 图标 → 最下面 **「退出 SkydiveVoice」**。
4. 再打开它：`Command ⌘` + `空格` → 输入 `SkydiveVoice` → 回车。

![系统设置“录屏与系统录音”页面；橙框标出 SkydiveVoice 一行，开关为蓝色（已开）](images/02_screen_recording_permission.png)

截图说明：蓝色 = 已开。**只改 SkydiveVoice 这一行**，其他 App 不用动。

---

## 5. 允许「辅助功能」

退出重开 SkydiveVoice 后，它会再弹一个提示。还是点「打开系统设置」。

1. 左边点 **隐私与安全性** → **设备控制和数据访问**。
   （旧版 macOS 里这个页面叫 **辅助功能**。）
2. 找到 **SkydiveVoice**，打开它。
3. 再点菜单栏图标 → 退出 SkydiveVoice → 重新打开。

![系统设置“设备控制和数据访问”页面；橙框标出 SkydiveVoice 一行，开关为蓝色（已开）](images/03_accessibility_permission.png)

**检查一下：** 点菜单栏的 SkydiveVoice 图标，第一行应该显示：

> 正在监听 Skydive…（快速模式）

如果显示「正在监听（普通模式，可开辅助功能提速）」，说明辅助功能还没生效——通常是没退出重开。
如果显示「需要“屏幕录制”权限」，回到第 4 步。

> 不要在正常安装时跑 `tccutil reset`。只有授权真的坏了才用：
> `tccutil reset ScreenCapture com.yasenaimaiti.SkydiveVoice` 和
> `tccutil reset Accessibility com.yasenaimaiti.SkydiveVoice`，然后从第 4 步再来。
> **重新安装 App 会让系统把它当“新 App”，两个权限又要重新点。授权一次后别乱重装。**

---

## 6. 在 Codex 里试一句

1. 切到 Codex 窗口。
2. 如果输入框现在是语音模式，按 **`Command ⌘` + `D`** 切到 **Typing（打字）** 模式。
   （也可以在终端粘贴：`defaults write com.openai.sky.dive skydive.launcherInput text`。）
3. 在 **Control computer** 输入框里输入，然后按回车：

   > 请只回复：测试完成。

4. Codex 会先显示 Working，然后屏幕上会出现这样一句话：

![Codex 的回复浮层截图：黑底白字“测试完成。”](images/10_skydive_reply.png)

**SkydiveVoice 会在这句话出现后把它读出来。**

再看一下菜单栏图标：第一行应该是「快速模式」，第二行应该是：

> 最近：测试完成

![SkydiveVoice 展开菜单的截图：上面是监听状态和“最近：测试完成”，下面是暂停、音色、语速等菜单项](images/08_skydivevoice_menu.png)

- 截图说明：看到「最近：测试完成」，说明它刚刚读对了。
- 没听到声音？先看系统音量，然后点菜单 →「音色 → 试听当前音色」。
  如果试听有声、但刚才没读，检查菜单第一行是不是「暂停朗读」。
- 如果弹窗写 `Working` 结束后却**没有回复**，这是 Codex 偶尔会这样；再发一次「请只回复：测试完成。」就好。

**验收完成。** 退出语音测试时，把输入方式切回语音：

```sh
defaults write com.openai.sky.dive skydive.launcherInput voice
```

---

## 7. 选音色和语速

点菜单栏的 SkydiveVoice 图标。中间有 **「音色」** 和 **「语速」**，点右箭头能展开。

![SkydiveVoice 的音色子菜单截图：当前勾选“豆包 · 儒雅逸辰”，下面还有青年、云希、云扬等音色以及婷婷/Eddy](images/09_voice_menu.png)

- **「音色」**裡有：豆包 · 儒雅逸辰 / 儒雅青年，云希 / 云扬 / 云健 / 晓晓（在线），婷婷 / Eddy（本机离线）。
- **「语速」**有：很慢 / 慢 / 默认 / 快 / 很快。点一下就会试听。
- **没有豆包 key 的时候**：就先用 **「婷婷（本机）」** 或 **「Eddy（本机）」**，不需要联网。
  第一次装好的默认音色是「云希」，它在网上合成；不想联网就选婷婷。
- 菜单最下面有「试听当前音色」。
- 「贾维斯口吻」：打开后会在每句前面加“先生，”、把“你”改成“您”；默认关闭。

截图里勾的是“豆包 · 儒雅逸辰”，那是**这台示例机器已经配好了豆包 key 之后**的状态。
你的菜单里勾选的是哪一个都可以；按名字选自己的音色。想用豆包，继续下一步。

---

## 8. （可选）配豆包音色

> 只想要「婷婷」或「Eddy」的人，**可以跳过这一整节**，直接看最后的「卸载」。
> 注意：这里的豆包语音是在**火山引擎网站**上开通的，不是在手机「豆包 App」里。

### 8.1 在浏览器里拿 API Key

1. 用 Chrome 打开：**https://console.volcengine.com/speech/new**
   按提示用手机号登录/注册，并按页面要求做实名认证。
2. 在豆包语音控制台左边点 **语音合成**。看到「Doubao-TTS 3.0」和「20,000 字数」的页面。
3. 看页面**右上角**，点 **「API 调用」**。

![豆包语音合成页面；橙框标出右上角的 API 调用按钮；旁边能看到 1.90 万字的免费额度](images/04_doubao_tts_page.png)

4. 弹出的「快捷 API 接入」窗口里：**STEP1 获取 API Key** → 点「创建 API Key」→ 点「点击创建」。
   页面上会列出一串以 `****` 遮住的 key。点眼睛图标可以看到、点复制按钮可以复制。
   **这串 key 相当于密码，别发给别人，也别贴到 GitHub。**
5. 展看 **STEP2 选择模型并开通**：选「语音合成 3.0」→ 点「开通」。
   弹窗里会有一份协议，勾选同意后确认开通。

![豆包语音的“快捷 API 接入”窗口；STEP1 展开，表格里 API Key 一列只显示星号，名称 SkydiveVoice](images/05_doubao_api_step1.png)

- 截图说明：API Key 列只显示星号，这是正常的。
- 第一次用有新用户免费额度：**20,000 字符，半年有效**；用完按 1.5 元 / 万字符算。
  开通以后默认是“按字数后付费”，不用先充很多钱。
- 如果提示**没有权限 / 需要企业**：按页面提示做；不想折腾就跳过豆包，用本机音色。

### 8.2 把 key 存到本机

点击“复制”后，回到终端，粘贴下面三行并回车：

```sh
umask 077
mkdir -p "$HOME/Library/Application Support/SkydiveVoice"
pbpaste > "$HOME/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
```

> `pbpaste` 的意思是把**剪贴板里刚复制的 key** 写进一个本机文件。
> 文件只有你这个用户能读；不要把它上传，也不要 commit 到 GitHub。
> 这个文件要放在 `~/Library/Application Support/SkydiveVoice/` 里，文件名必须叫 `doubao_api_key.txt`。

然后点菜单栏图标 →「音色」→ 选 **豆包 · 儒雅逸辰**（或 **儒雅青年**）。

- 免费额度用完后按量付费，无月费；如果只是偶尔用，一个月通常只要几块钱。
- 如果豆包的 key 没写对、没网或者额度用完，它会自动用本机声音兜底，不会完全没有声音。
- 接进 SkydiveVoice 时语言是自动识别的，**不要**在 API 里传 `language_code: zh-CN`（会报 Unsupported）。

---

## 9. 出问题怎么查

先在终端里跑这个只读检查（在 Skill 文件夹里）：

```sh
bash scripts/doctor.sh
```

它会列出 App 版本、是否在运行、当前音色设置、key 文件权限、Python/ffplay 是否可用；**不会打印 key 的内容**。

| 现象 | 怎么办 |
|---|---|
| 菜单第一行是「普通模式」 | 辅助功能没开或没退出重开 → 回到第 5 步 |
| 菜单第一行是「需要“屏幕录制”权限」 | 开关打开后要退出重开 App → 第 4 步 |
| 完全没声音 | 看音量；点「音色 → 试听当前音色」；看是否点了「暂停朗读」 |
| 有「最近：测试完成」但没声 | 试听一下；确认是不是选到了豆包（缺 key 时会退回本机声音） |
| 发完消息，Working 结束后没有回复 | Codex 偶尔会这样；再发一次，不是 SkydiveVoice 的问题 |
| 听到的是半句 / 最后多了一个 `●` | 旧版本问题；当前版已经修好。去掉旧版重装当前版 |
| 读了旧消息 / 读了两遍 | 检查是不是刚重装/重开过程；菜单「暂停朗读」可以停 |
| 豆包音色没声、退回本机声 | key 文件是否存在；是否在 API 窗口开通了 3.0 模型；免费额度是否用完 |
| 终端提示 command not found | 确认命令没有漏字，注意格子里的换行；从本文代码块重新复制 |
| 终端说 no such file | 第 2 步解压后的文件夹位置不对；用「把文件夹拖进终端」的方法 |

**调试日志**（想进一步看时用，完了要关掉）：

```sh
touch /tmp/skydivevoice-debug-on
# 在菜单栏退出并重开 SkydiveVoice
tail -f /tmp/skydivevoice-app.log
# 看完之后：
rm -f /tmp/skydivevoice-debug-on
```

看到 `Working -> done` → `win ...: 文字` → `SPEAK: 文字` → `voice=... (stream)` 就说明正常。

---

## 10. 不用了怎么卸载

在能看见 `scripts` 的那个 Skill 文件夹里打开终端，粘贴：

```sh
bash scripts/uninstall.sh
```

它会删除 `~/Applications/SkydiveVoice.app`、本机豆包 key 和设置。
然后打开 **系统设置 → 隐私与安全性**，把「录屏与系统录音」和「设备控制和数据访问」里的
SkydiveVoice 条目移除即可。

不想用命令：把 `~/Applications/SkydiveVoice.app` 拖到废纸篓，再手动删掉
`~/Library/Application Support/SkydiveVoice` 文件夹。

> 屏幕录制权限能看整个屏幕。SkydiveVoice 只抓 Codex 的回复浮层；识别出的文字会发给你选的 TTS：
> 「婷婷 / Eddy」不出本机；豆包发火山引擎；Edge 云音色发微软。请自己判断是否接受。
