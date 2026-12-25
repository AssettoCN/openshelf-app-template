# 3 分钟上手 OpenShelf 插件模板

用这个模板创建一个 Assetto Corsa（神力科莎）CSP 0.3.x Lua 应用。示例窗口里有一个计数器，点击「点一下」就能检查脚本是否加载成功。建议使用 CSP 0.3.1 build 4302 或更新的 0.3.x 版本。

## 1. 创建仓库并改名

点击 **[Use this template](https://github.com/AssettoCN/openshelf-app-template/generate)** → **Create a new repository**，选 Public，给新仓库取名，例如 `my-lap-tool`。把新仓库克隆到本地，进入仓库根目录。

选一个唯一的插件标识（app id），长度为 2–64 个字符，以小写字母或数字开头，只用小写字母、数字、短横线或下划线。以下示例使用 `my-lap-tool`。

| 位置 | 需要改什么 |
| --- | --- |
| 根目录 | 把 `openshelf_template.lua` 改名为 `my-lap-tool.lua`。保留 `function script.windowMain(dt)` 入口，其他 Lua 模块放在 `lib/` 等子目录。 |
| `manifest.ini` 的 `[ABOUT]` | 把 `NAME`、`AUTHOR`、`DESCRIPTION` 改为插件名、作者和一句话介绍。首次发布保留 `VERSION = 1.0.0`。 |
| `manifest.ini` 的 `[WINDOW_...]` | 把 `ID` 改成 `my-lap-tool`，`NAME` 改成窗口标题。保留 `FUNCTION_MAIN = windowMain` 和 `ICON = icon.png`。 |
| `icon.png` | 换成自己的方形 PNG，边长 64–512 像素，文件不超过 256 KB。 |

在游戏根目录下建 `apps/lua/my-lap-tool/`，放入 `manifest.ini`、`my-lap-tool.lua`、`icon.png`、`LICENSE` 及资源。进入赛道，从右侧应用栏打开窗口。**主脚本名（去掉扩展名）、模板窗口 ID、安装目录名和投稿标识要一致。**

## 2. 推送标签，自动打包

确认新仓库已启用 GitHub Actions，保存改动后在仓库根目录执行以下命令。

```sh
git add .
git commit -m "完成第一个插件"
git push
git tag v1.0.0
git push origin v1.0.0
```

打开 Actions →「发布 OpenShelf 插件」。成功后到 Releases 查看 `my-lap-tool-v1.0.0.zip` 和 `SHA256SUMS.txt`（含 SHA-256 和字节数）。下载 ZIP 解压到游戏根目录，确认文件直接位于 `apps/lua/my-lap-tool/`。

- 每次更新先改 `VERSION`，再推送对应的新标签，例如 `1.0.1` 对应 `v1.0.1`。
- 工作流打包已跟踪的应用文件，排除根目录的 `.github/`、`examples/`、`README.md`、`NOTICE.md`、`.gitignore`。只提交要随应用分发的资源，保留 [MIT 许可](LICENSE)。
- 一个 Release 只放一个 ZIP。GitHub 自动提供的 Source code 不是安装包。

## 3. 到商店投稿

1. 用 GitHub 登录 [OpenShelf 投稿页](https://openshelf.acmods.cn/author/new)，按提示授权 GitHub App 读取新仓库。选择发布空间和仓库，展开「高级选项」，填入发布标签 `v1.0.0`，点击「解析选中仓库」。
2. 确认插件标识是 `my-lap-tool`，核对图标、名称、作者、简介和版本。主分类六选一，分别为仪表与 HUD、驾驶辅助、圈速与遥测、摄影与画面、车辆与调校、实用工具。
3. 开源协议填 `MIT`。可填搜索关键词（tags），例如 `lap-time, hud`。提交后在作者工作台查看静态扫描和审核进度。

请投稿自己的插件，保留模板仓用于学习和验证。

## 进阶示例

三个示例都适用于 CSP 0.3.1 build 4302+，默认不加载。先按第 1 步改名并保存计数器版本，再任选一个示例，把**文件内容**复制到你的主脚本（如 `my-lap-tool.lua`），替换原内容。根目录仍只保留这一个 Lua 文件。按下方说明修改 `manifest.ini`，把主脚本和清单同步到游戏安装目录，重新进入赛道。

保留模板的 `LAZY = FULL` 时，从应用栏打开窗口才会加载脚本，关闭所有窗口会卸载脚本。发布工作流已排除根目录的 `examples/`，可以保留或删除这个目录。要复用示例中的函数，请把它们放进主脚本或 `lib/`，避免安装包依赖 `examples/`。

### 透明全屏 HUD

将 [hud.lua](examples/hud.lua) 用作主脚本，在 `manifest.ini` 末尾添加以下内容。

```ini
[UI_CALLBACKS]
IN_GAME = fullscreenUI
```

打开主窗口，勾选「显示车速和转速」。`script.fullscreenUI` 会通过 `ui.transparentWindow` 在屏幕右下角显示自车的 km/h 和 RPM。`ac.storage` 会记住开关状态。取消勾选后，回调每帧直接返回，跳过车辆数据读取和绘制。

### 3D 调试绘制

将 [draw3d.lua](examples/draw3d.lua) 用作主脚本，在 `manifest.ini` 末尾添加以下内容，注意 `Draw3D` 的大小写。

```ini
[RENDER_CALLBACKS]
TRANSPARENT = Draw3D
```

勾选「显示车前调试球」后，`script.Draw3D(dt)` 会用 `render.debugSphere` 在自车前方 5 米处绘制一个随车转向的球。试着修改 `distanceAhead` 调整距离。调试结束后取消勾选，停止绘制。

### 多窗口与设置持久化

将 [multi_window_settings.lua](examples/multi_window_settings.lua) 用作主脚本，用下面两段**替换** `manifest.ini` 中原有的窗口段，保留 `[ABOUT]` 和 `[CORE]`。把 `my-lap-tool` 换成自己的插件标识。附加窗口用独立的 ID 和节名 `[WINDOW_1]`，避免打包时出现重复的 `[WINDOW_...]`。

```ini
[WINDOW_...]
ID = my-lap-tool
NAME = 当前车速
ICON = icon.png
FUNCTION_MAIN = windowMain
FLAGS = SETTINGS
FUNCTION_SETTINGS = windowMainSettings
FUNCTION_ON_SHOW = onShowWindowMain
FUNCTION_ON_HIDE = onHideWindowMain
SIZE = 300, 110

[WINDOW_1]
ID = peak-speed
NAME = 最高车速
ICON = icon.png
FUNCTION_MAIN = windowPeak
SIZE = 240, 110
```

从应用栏打开「当前车速」和「最高车速」。在主窗口标题栏点设置，切换到 mph，两个窗口会一起换算单位。保持「最高车速」打开，关闭主窗口会停止记录，重新打开主窗口会从头记录。关闭所有窗口再打开，`ac.storage` 仍会保留单位选择。

## 来源与致谢

感谢 x4fab 的 HelloWorld 演示应用（MIT）。以上进阶示例参考其 HUD、3D 绘制和多窗口设计思路重写。模板和示例均采用 [MIT 许可](LICENSE)。
