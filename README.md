# SkydiveVoice Skill（分享包）

> 想要《钢铁侠》里「贾维斯」那样的电脑助手？Skydive 已经能操作电脑，但它只会把回复显示成屏幕上的文字。SkydiveVoice 就是给它装的一张「嘴」：文字一出现，它就念出来。

这是一个 **Agent Skill + 独立菜单栏 App**：让 OpenAI Skydive 显示在浮层上的回复被 OCR 读出并语音播报。

- **图文安装教程（先看这个）：[docs/SETUP.md](docs/SETUP.md)**
- 给 AI 的说明书：[SKILL.md](SKILL.md)
- 本机完整安装/验收报告：[INSTALL-REPORT.md](INSTALL-REPORT.md)
- App 分享包：`release/SkydiveVoice-0.1.0.zip`（解压得到 `SkydiveVoice.app`）

## 它不能替你做的

- 不能替你给系统权限：**屏幕录制** 和 **辅助功能 / 设备控制和数据访问** 必须你亲手点。
- 不能替你申请豆包 API Key；key 也不要发给 AI。
- 不是 OpenAI 官方能力，只靠 Skydive 当前版本的浮层截面 OCR，Skydive 更新后可能失效。

## 快速开始

第一次安装请跟着 **[docs/SETUP.md](docs/SETUP.md)** 走——每一步有截图和文字说明，
账号和侧边栏都已裁掉。也可以让 Agent 读 `SKILL.md`，或自己执行：

```sh
bash scripts/install.sh
bash scripts/doctor.sh
```

先授予两个权限、重开 App，再在菜单栏喇叭里选音色；没有豆包 key 时先用「婷婷（本机）」或
「Eddy（本机）」，没有网络也能读。
