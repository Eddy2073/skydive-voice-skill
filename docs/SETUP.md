# 给 Codex 装一张嘴：SkydiveVoice 安装教程

想要《钢铁侠》里「贾维斯」那样的电脑助手？Skydive 已经能操作电脑、回答问题，但它只会把回复显示成屏幕上的文字，不能开口。SkydiveVoice 就是给它装的一张「嘴」：文字一出现，它就念出来。

适用环境：**Apple Silicon Mac、macOS 26 或更新**，已安装并登录 Codex（Skydive）。

本文覆盖从下载到验收的完整安装流程。**不需要会编程**：终端里需要输入的命令都已经写在下方，可以直接复制。
整个流程会用到：浏览器、Finder、系统设置和终端。
每个关键界面都配了截图和对应的文字说明。
（共 10 张真实截图 + 1 张明确标注的「终端示意」。）

> 文中的 **Codex** 指 OpenAI 桌面端里那个能操作电脑的助手（界面里有时写 **Skydive** 或 `Control computer`）。
> 截图来自 macOS 27.0.1；你的系统版本、语言不同时，按钮文字可能略有差异。
> 截图里的账号头像、侧边栏和登录信息都裁掉了。

---

## 它是什么

SkydiveVoice 是**菜单栏里的一个小图标**（本文也叫它小喇叭）。Codex 把回复显示在屏幕上时，它会把文字认出来并读给你听。

- 不改 Codex，不替你点按钮；
- GitHub 页面无需登录即可下载；
- 可以直接用 Mac 自带的「婷婷」声音试运行，不需要注册任何网站；
- **想要更像“贾维斯”的声音**（可选，第 8 步）：再接豆包的语音服务。豆包有免费额度。

**主线步骤（8 步）：**

1. 下载一个压缩包
2. 解压它
3. 在终端粘贴两条命令
4. 开「屏幕录制」权限
5. 开「辅助功能」权限
6. 在 Codex 里说一句话，验收
7. 选音色和语速
8. （可选）配豆包音色

> 装好之后，日常使用不需要再跑这些步骤：让 SkydiveVoice 保持运行、菜单显示「正在监听…」即可，
> Codex 出现新回复时会自动朗读。

---

## 1. 从 GitHub 下载

在 Chrome（或你常用的浏览器）打开：

**https://github.com/Eddy2073/skydive-voice-skill**

这个仓库是公开的，**无需登录即可下载**。

在文件列表的右上角有绿色的 **Code** 按钮。点它会出现一个菜单，里面最后一项是 **Download ZIP**。

![GitHub 仓库页面；橙框标出绿色 Code 按钮和菜单里的 Download ZIP](images/06_github_download_zip.png)

- 截图说明：绿色按钮 `Code` 打开菜单 → 点击 `Download ZIP`。
- 下载会保存到「下载 / Downloads」文件夹，名字是 `skydive-voice-skill-main.zip`。
- 如果浏览器提示是否允许下载，点「允许」即可。

---

## 2. 解压压缩包

1. 点程序坞里的 **Finder** 图标（蓝白笑脸）。
2. 左边栏点「下载 / Downloads」。
3. 找到刚下载的 `skydive-voice-skill-main.zip`，**双击它**。

解压出来一个文件夹，名字是 `skydive-voice-skill-main`。点进去，你会看到这些文件：

![Finder 里的 Skill 文件夹；列出了 docs、release、scripts、source 等文件夹和 README/SKILL.md](images/07_finder_folder.png)

- 截图说明：能看到 `docs`、`scripts`、`release`、`source` 这几个文件夹和 `SKILL.md`，就对了。
- 如果解压后文件夹里还套着一层同名文件夹，就继续点进去；最终要看到 `scripts` 这一层。
- 如果双击后被别的压缩软件打开，而不是解压出文件夹：右键 → 打开方式 → 系统自带的「归档实用工具」。

---

## 3. 打开终端，粘贴两条安装命令

**终端**是 Mac 自带的一个黑色窗口，用来执行命令。打开后，把下面给出的两条命令依次输入进去。

1. 同时按键盘上的 **`Command ⌘` + `空格`**。屏幕中间会出现一个搜索框（聚焦搜索）。
2. 输入 **终端**（如果系统是英文就输入 `Terminal`），按 **回车**。
   如果搜索不到，可以打开「访达 → 应用程序 → 实用工具 → 终端」。

现在会出现一个终端窗口。开头可能有你的名字和一串路径，那是命令提示符。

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

终端会显示几行安装信息，随后 App 自动打开。这个脚本只做两件事：把 `SkydiveVoice.app` 复制到你的
「应用程序」文件夹，然后打开它。

- 如果终端问“Terminal 想访问你的下载文件夹”之类 → 点「好 / 允许」。
- 如果提示 `No such file or directory` 或 `Operation not permitted`，看第 9 节「出问题怎么查」。
- 装好后，终端窗口可以按 `Command ⌘` + `Q` 关掉。

---

## 4. 允许「屏幕录制」

现在看屏幕**最上方**的菜单栏右侧（Wi-Fi、电池、日期那一排）。多了一个 SkydiveVoice 的小图标。
它看起来像一个喇叭／双箭头，点它会弹出一个菜单。

![主屏顶部菜单栏截图；橙色框标出 SkydiveVoice 的菜单位置](images/01_menu_bar.png)

第一次打开 App 时，它会弹出一个对话框。点 **「打开系统设置」**；然后：

1. 在系统设置左侧点 **隐私与安全性**，再点 **录屏与系统录音**。
2. 在列表里找到 **SkydiveVoice**，把它那一行的开关打开（变成蓝色）。
   - 系统可能让你输入 Mac 密码或按指纹，这是正常的。
3. 点菜单栏的 SkydiveVoice 图标 → 最下面 **「退出 SkydiveVoice」**。
4. 再打开它：`Command ⌘` + `空格` → 输入 `SkydiveVoice` → 回车。

![系统设置“录屏与系统录音”页面；橙框标出 SkydiveVoice 一行，开关为蓝色（已开）](images/02_screen_recording_permission.png)

截图说明：蓝色 = 已开。**只改 SkydiveVoice 这一行**，其他 App 不用动。

---

## 5. 允许「辅助功能」

退出重开 SkydiveVoice 后，它会再弹一个提示。还是点「打开系统设置」。

1. 在系统设置左侧点 **隐私与安全性** → **设备控制和数据访问**。
   （旧版 macOS 里这个页面叫 **辅助功能**。）
2. 找到 **SkydiveVoice**，打开它。
3. 再点菜单栏图标 → 退出 SkydiveVoice → 重新打开。

![系统设置“设备控制和数据访问”页面；橙框标出 SkydiveVoice 一行，开关为蓝色（已开）](images/03_accessibility_permission.png)

**检查一下：** 点菜单栏的 SkydiveVoice 图标，第一行应该显示：

> 正在监听 Skydive…（快速模式）

如果显示「正在监听（普通模式，可开辅助功能提速）」，说明辅助功能还没生效——通常是没退出重开。
如果显示「需要“屏幕录制”权限」，回到第 4 步。

> 正常安装不需要运行 `tccutil reset`；只有授权状态异常时才用它。
> `tccutil reset ScreenCapture com.yasenaimaiti.SkydiveVoice` 和
> `tccutil reset Accessibility com.yasenaimaiti.SkydiveVoice`，然后从第 4 步再来。
> **重新安装后，macOS 可能把 SkydiveVoice 当成一个新 App，需要重新授权这两个权限。安装完成后尽量不要再重装。**

---

## 6. 在 Codex 里试一句

1. 回到 Codex 窗口。
2. 如果输入框现在是语音模式，按 **`Command ⌘` + `D`** 切到 **Typing（打字）** 模式。
   如果快捷键没有反应，也可以在终端里执行：`defaults write com.openai.sky.dive skydive.launcherInput text`。
3. 在 **Control computer** 输入框里输入，然后按回车：

   > 请只回复：测试完成。

4. Codex 会先显示 Working，然后屏幕上会出现这样一句话：

![Codex 的回复浮层截图：黑底白字“测试完成。”](images/10_skydive_reply.png)

**SkydiveVoice 会在这句话出现后把它读出来。**

再看一下菜单栏图标：第一行应该是「正在监听 Skydive…（快速模式）」，第二行应该是：

> 最近：测试完成

![SkydiveVoice 展开菜单的截图：上面是监听状态和“最近：测试完成”，下面是暂停、音色、语速等菜单项](images/08_skydivevoice_menu.png)

- 截图说明：看到「最近：测试完成」，说明它刚刚读对了。
- 没听到声音？先看系统音量，然后点菜单 →「音色 → 试听当前音色」。
  如果试听有声、但刚才没读，检查菜单第一行是不是「暂停朗读」。
- 如果 Codex 显示完 `Working` 后**没有回复**：Codex 偶尔会这样，重新发一次「请只回复：测试完成。」即可。

**验收通过。** 把输入方式切回语音（如果刚才改过）：

```sh
defaults write com.openai.sky.dive skydive.launcherInput voice
```

---

## 7. 选音色和语速

点菜单栏的 SkydiveVoice 图标。中间有 **「音色」** 和 **「语速」**，点右箭头能展开。

![SkydiveVoice 的音色子菜单截图：当前勾选“豆包 · 儒雅逸辰”，下面还有青年、云希、云扬等音色以及婷婷/Eddy](images/09_voice_menu.png)

- **「音色」**里有：豆包 · 儒雅逸辰 / 儒雅青年，云希 / 云扬 / 云健 / 晓晓（在线），婷婷 / Eddy（本机离线）。
- **「语速」**有：很慢 / 慢 / 默认 / 快 / 很快。点一下就会试听。
- **没有豆包 API Key 时**：可以先用 **「婷婷（本机）」** 或 **「Eddy（本机）」**，不需要联网。
  全新安装的默认音色是「云希」，它需要联网合成；离线使用请选婷婷。
- 菜单最下面有「试听当前音色」。
- 「贾维斯口吻」：打开后会在每句前面加“先生，”、把“你”改成“您”。新安装默认开启；
  这台示例机器上把它关掉了。按自己的需要开关。

截图里勾的是“豆包 · 儒雅逸辰”，那是**这台示例机器已经配好了豆包 key 之后**的状态。
你的菜单勾选可能和截图不同，按名称选择即可。想用豆包，继续下一步。

---

## 8. （可选）配豆包音色

> 如果只用「婷婷」或「Eddy」，**可以跳过这一整节**，直接看最后的「卸载」。
> 注意：这里的豆包语音是在**火山引擎网站**上开通的，不是在手机「豆包 App」里。

### 8.1 在浏览器里拿 API Key

1. 用 Chrome 打开：**https://console.volcengine.com/speech/new**
   按提示用手机号登录/注册，并按页面要求做实名认证。
2. 在豆包语音控制台左边点 **语音合成**。页面上方能看到模型 **Doubao-TTS 3.0**。
   新用户的免费额度是 20,000 字数（示例截图已经用掉一点，显示 1.90 万字）。
3. 看页面**右上角**，点 **「API 调用」**。

![豆包语音合成页面；橙框标出右上角的 API 调用按钮；旁边能看到 1.90 万字的免费额度](images/04_doubao_tts_page.png)

4. 弹出的「快捷 API 接入」窗口里：**STEP1 获取 API Key** → 点「创建 API Key」→ 点「点击创建」。
   页面上会列出一串以 `****` 遮住的 key。点眼睛图标可以看到、点复制按钮可以复制。
   **这串 key 相当于密码，别发给别人，也别贴到 GitHub。**
5. 展开 **STEP2 选择模型并开通**：选「语音合成 3.0」→ 点「开通」。
   弹窗里会有一份协议，勾选同意后确认开通。

![豆包语音的“快捷 API 接入”窗口；STEP1 展开，表格里 API Key 一列只显示星号，名称 SkydiveVoice](images/05_doubao_api_step1.png)

- 截图说明：API Key 列只显示星号，这是正常的。
- 新用户有免费体验额度：**20,000 字符，半年有效**；用完按 1.5 元 / 万字符算。
  开通以后默认是“按字数后付费”，无需预先充值。
- 如果页面要求企业认证：按提示办理；不需要豆包就直接跳过，用本机音色。

### 8.2 把 key 存到本机

复制 API Key 后，在终端里依次执行下面三行（如果已经关掉终端，按第 3 步重新打开并进入 Skill 文件夹）：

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
- 如果豆包 key 无效、没网或者额度用完，它会自动改用本机声音兜底，不会完全没有声音。

---

## 9. 出问题怎么查

在 Skill 文件夹里运行下面的只读检查（如果已关掉终端，按第 3 步重新打开）：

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
| 听到的是半句 / 最后多了一个 `●` | 旧版本的问题；请用最新包重新安装，并重新完成第 4–5 步授权 |
| 读了旧消息 / 读了两遍 | 检查是不是刚重装/重开过程；菜单「暂停朗读」可以停 |
| 豆包音色没声、退回本机声 | key 文件是否存在；是否在 API 窗口开通了 3.0 模型；免费额度是否用完 |
| 终端提示 `command not found` | 确认命令没有漏字，也不要把两行并成一行；从本文代码块完整复制 |
| 终端提示 `No such file or directory` | 第 2 步解压后的文件夹位置不对；按第 3 步把文件夹拖进终端 |
| 终端提示 `Operation not permitted` | 先确认在第 3 步的 Skill 文件夹里运行；仍出现就重新打开终端再执行 |

**调试日志**（需要进一步排查时使用，用完请关掉）：

```sh
touch /tmp/skydivevoice-debug-on
# 在菜单栏退出并重开 SkydiveVoice
tail -f /tmp/skydivevoice-app.log
# 看完之后：
rm -f /tmp/skydivevoice-debug-on
```

看到 `Working -> done` → `win ...: 文字` → `SPEAK: 文字` → `voice=... (stream)` 就说明正常。
停止日志跟踪：在终端里按 `Control` + `C`。

---

## 10. 不再使用时的卸载方法

在能看见 `scripts` 的那个 Skill 文件夹里打开终端，粘贴：

```sh
bash scripts/uninstall.sh
```

它会删除 `~/Applications/SkydiveVoice.app`、本机豆包 key 和设置。
然后打开 **系统设置 → 隐私与安全性**，把「录屏与系统录音」和「设备控制和数据访问」里的
SkydiveVoice 条目移除（选中该行，点列表下方的 `−`），即可。

不想用命令：把 `~/Applications/SkydiveVoice.app` 拖到废纸篓，再手动删掉
`~/Library/Application Support/SkydiveVoice` 文件夹。

> 屏幕录制权限能看整个屏幕。SkydiveVoice 只抓 Codex 的回复浮层；识别出的文字会发给你选的 TTS：
> 「婷婷 / Eddy」不出本机；豆包发火山引擎；Edge 云音色发微软。请自己判断是否接受。
