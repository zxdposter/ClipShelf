<div align="center">

<img src="docs/images/app-icon.png" width="88" height="88" alt="">

# ClipShelf

**按 ⇧⌘V 打开 Mac 剪贴板历史，找回文字、链接、图片和文件。连截图里的字也能搜。**

[English](README.md) · **简体中文**

macOS 14 及以上 · 历史保存在本机 · 无需账号或订阅

[**下载 Apple 芯片版**](https://github.com/zxdposter/ClipShelf/releases/download/v0.16.0/ClipShelf-0.16.0-macOS-arm64.dmg) · [**下载 Intel 版**](https://github.com/zxdposter/ClipShelf/releases/download/v0.16.0/ClipShelf-0.16.0-macOS-x86_64.dmg) · [0.16.0 更新说明与 ZIP](https://github.com/zxdposter/ClipShelf/releases/tag/v0.16.0)

</div>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/clipboard-dark-zh.jpg">
  <img src="docs/images/clipboard-zh.jpg" alt="ClipShelf 面板中的笔记、色值、旅行指南、图片和常用回复">
</picture>

[安装与升级](#安装与升级) · [快速上手](#快速上手) · [转换后粘贴](#转换后粘贴) · [前后记录](#查看前后复制记录) · [关联收藏集](#为应用关联收藏集) · [搜索](#搜索与预览) · [快捷键](#快捷键) · [隐私与备份](#隐私与备份) · [终端命令](#终端命令)

## 安装与升级

**Homebrew** 会自动选择适合这台 Mac 的版本，并安装 `fcp` 和 `cpx` 两个终端命令。

```sh
brew install --cask zxdposter/tap/clipshelf
```

已通过 Homebrew 安装的用户，退出 ClipShelf 后运行 `brew upgrade --cask zxdposter/tap/clipshelf` 即可升级。

**手动安装**时，打开上方对应的 DMG，把 ClipShelf 拖到「应用程序」，再从那里启动。使用 ZIP 时先解压。若要从手动安装切换到 Homebrew，先退出 ClipShelf，将原来的应用移出「应用程序」，保留历史和设置。

<details>
<summary>安装时提示信任，或 macOS 阻止打开</summary>

- 如果 Homebrew 提示需要信任，核对 [Cask 配方](https://github.com/zxdposter/homebrew-tap/blob/main/Casks/clipshelf.rb) 后运行 `brew trust --cask zxdposter/tap/clipshelf`，再重试安装。
- ClipShelf 使用固定的[项目签名](signing/README.md)，尚未经过 Apple 公证。首次打开被阻止时，确认下载来自本项目的 [GitHub Releases](https://github.com/zxdposter/ClipShelf/releases)，再到 **系统设置 → 隐私与安全性 → 仍要打开**。
- 若仍提示应用损坏，请先重新下载并核对文件。仅在确认副本可信后，才考虑用下面的命令移除该应用的下载隔离属性。此操作不会为应用添加 Apple 公证。

```sh
xattr -dr com.apple.quarantine /Applications/ClipShelf.app
```

</details>

## 快速上手

1. 打开 ClipShelf，像平常一样用 **⌘C** 复制两段不同的文字。
2. 在准备粘贴的位置按 **⇧⌘V**。最新的一条在左边，按 **→** 选中上一条。
3. 按 **空格** 预览，再按一次返回。按 **回车** 或双击卡片完成粘贴。

**想自己按 ⌘V？** 在 **设置 → 通用 → 粘贴方式** 选择「到剪贴板」。也可以在面板中按 **⌘C**，只复制当前选择。

直接粘贴和顺序粘贴需要 macOS 辅助功能权限。在 **设置 → 通用 → 允许直接粘贴…** 打开系统设置，为 ClipShelf 开启「辅助功能」（部分系统显示为「设备控制与数据访问」）。未授权时仍可浏览、搜索和手动复制。

## 粘贴模板（开发版）

选择 **… → 新建粘贴模板…**，或右键文字、链接卡片选择 **粘贴模板…**。例如输入以下内容。

```text
{{date}} {{time}} · {{项目}}
今日进展：{{进展}}
相关链接：{{clipboard}}
```

日期、时间和 `{{uuid}}` 在打开编辑器时生成。同名字段只填一次。使用 `{{clipboard}}` 时需点击「填入剪贴板文字」，确认预览后再复制或粘贴。标记为机密、临时或 ClipShelf 凭证的内容不能填入。

「保存为卡片」保留占位符，在普通收藏集内保存会同时固定模板。下次右键选择「粘贴模板…」即可重新填写。直接按回车仍粘贴卡片原文。

## 转换后粘贴

分享一份旅行指南时，想保留「第二天」的页面参数，去掉邮件追踪参数？选中链接卡片按 **⌘K**，选择「移除链接追踪参数」并回车。

| 步骤 | 链接 |
| --- | --- |
| 原卡片 | `https://example.com/kyoto?day=2&utm_source=mail` |
| 粘贴结果 | `https://example.com/kyoto?day=2` |

![按 ⌘K 打开链接转换菜单，当前选中移除链接追踪参数](docs/images/transform-zh.jpg)

也可以右键选择「转换后粘贴…」。输入关键词筛选操作，用 **↑ ↓** 选择，**回车** 执行，**Esc** 取消。转换沿用当前粘贴方式，原卡片保持不变。

| 选中的卡片 | 可用操作 |
| --- | --- |
| 文字 | 转换大小写、去首尾空白、移除换行、按行排序或去重、格式化或压缩 JSON、URL 与 Base64 编解码 |
| 链接 | 移除 `utm_*`、`fbclid`、`gclid`、`msclkid` 参数，提取域名，生成 Markdown 链接，URL 编解码 |
| 图片 | 提取文字、转为 PNG 或 JPEG、压缩为 JPEG |
| 文件和文件夹 | 获取完整路径、文件名或所在目录。有原始路径的图片也支持这些操作 |
| 颜色 | 转为 RGB、HSL 或 HEX |

## 查看前后复制记录

记得那份指南，却想不起约在哪里见面？找到指南卡片，右键选择「查看前后复制记录」。即使从搜索结果或收藏集进入，也能看到全部历史中当时一起复制的内容。

![同一份京都指南复制过两次，两次之间是集合地点，之后是行程和咖啡馆信息](docs/images/nearby-copies-zh.jpg)

- 默认定位到这张卡片最近一次复制的时间。用 **← →** 浏览相邻记录，右上角的箭头可跳到原卡片的上一次或下一次复制。
- **空格** 预览，**回车** 粘贴，**Esc** 返回原来的搜索结果或收藏集。

普通历史里相同内容只显示一张卡片。再次复制时，ClipShelf 记录时间和来源，过去的记录显示这张卡片的当前内容。从面板粘贴不会新增复制记录。升级前已经去重的旧记录只能显示当时保存的时间。

## 为应用关联收藏集

把指南、行程和集合地点一起拖到 **＋ 收藏集**，命名为「旅行」。在 Safari 中按 **⇧⌘V**，右键点击「旅行」标签，选择「关联到 Safari」。下次从 Safari 呼出面板，就会直接看到这组卡片。

![从 Safari 呼出后自动选中旅行收藏集，标签上的链接图标表示已关联](docs/images/linked-collection-zh.jpg)

每个应用可关联一个收藏集，多个应用可以共用同一个收藏集。右键点击带链接图标的标签即可取消关联。未关联的应用沿用上次手动选择。

**注意删除范围。** 在收藏集内删除只会移出当前收藏集。在「全部记录」中删除则会同时移除所有收藏集里的这张卡片。两种操作都可以用 **⌘Z** 撤销。

<details>
<summary>查看多选与拖放示例</summary>

按住 **⌘** 点击可逐张增减选择，按住 **⇧** 点击可连续选择。把选中的卡片拖到已有收藏集，或拖到 **＋ 收藏集** 一次完成创建和添加。

![在灵感收藏集中同时选中图片和笔记](docs/images/collections-zh.jpg)

</details>

## 智能收藏集（开发版）

选择 **… → 新建智能收藏集…**。例如勾选「链接」，点击 **选择来源应用…**，搜索并勾选 Safari 和 Google Chrome，点击「完成」。内容填写 `github.com`，时间选择最近 7 天。任一指定应用复制的链接，只要同时满足内容和时间条件，就会出现在这里。

来源支持多选，可按应用名称、拼音或 Bundle ID 搜索。列表里找不到的应用可在底部手动填写。「不限来源」会清空来源条件，最后点击「保存」才会更新规则。

右键带 ✨ 的标签可编辑规则或关联应用。智能收藏集只筛选历史，不能拖入或直接删除卡片。匹配项仍按历史保留期清理，需要长期保留时请另行固定到普通收藏集。

## 搜索与预览

打开面板直接输入，或按 **⌘F**。可搜索内容、标题、来源应用和图片里的中英文。输入 `中文`、`zhongwen` 或 `zw` 都能找到「中文」。

在搜索框按 **回车** 进入结果，选中卡片后再按 **回车** 粘贴。如果高亮了来源应用建议，第一次回车会先确认该筛选条件。

![搜索中文时，截图中匹配的文字被高亮](docs/images/image-search-zh.jpg)

按 **⌘R** 给常用卡片取个好记的名字，之后就能按名字搜索。按 **⌘E** 可以编辑文字、旋转图片或移除图片背景。

<details>
<summary>用拼音、来源应用和卡片类型缩小范围</summary>

![用全拼 zhongwen 搜索中文](docs/images/search-pinyin-zh.jpg)

![用首字母 zw 搜索中文](docs/images/search-initials-zh.jpg)

用 **↑ ↓** 选择来源建议，也可以从筛选菜单多选应用，再加上关键词和内容类型。标签过多时会合并为数字，悬停查看完整列表，点击可逐个移除。

![多个来源应用合并为数字标签](docs/images/source-filters-zh.jpg)

</details>

<details>
<summary>从图片选取文字，查看文件位置或打开网页</summary>

- **图片**在本机后台识别，新图片和已有图片都能搜索。按空格放大后，支持实况文本的设备可直接选中文字并按 **⌘C** 复制，**⌘A** 全选。要提取整张图的文字，也可以按 **⌘K**。
- **文件、文件夹和图片文件**有原始路径时，预览中可选中路径复制，或点击「在 Finder 中显示」。
- **链接**按空格会在临时网页会话中打开，可以滚动和前进后退，不共享浏览器登录状态。打开预览会访问目标网站。

开发版的图片预览按原图比例调整窗口，大图自动缩放到面板上方的可用空间。

<img src="docs/images/image-preview-zh.jpg" width="820" alt="图片预览中高亮的中文搜索结果">

</details>

<details>
<summary>预览色值并复制颜色代码</summary>

单独复制 `#3B82F6` 这样的六位 HEX 色值，卡片会显示实际颜色。按「颜色」筛选，再按空格放大。预览里的 HEX、RGB、HSL 和 HSB 代码均可选中复制，直接粘贴卡片则保留原文。

![筛选后并排显示的深浅色值卡片](docs/images/color-cards-zh.jpg)

<img src="docs/images/color-preview-zh.jpg" width="660" alt="可选中复制的 HEX、RGB、HSL 和 HSB 代码">

</details>

## 一次使用多张卡片

| 需要做什么 | 操作 |
| --- | --- |
| 快速粘贴其中一张 | 单独按住 **⌘** 查看编号和时间，按 **⌘1–9** 粘贴对应卡片 |
| 合并几段文字 | 多选文字卡片后按 **回车**。内容按面板顺序排列，段落之间换行 |
| 自定义合并（开发版） | 多选文字、链接或颜色卡片，右键选择 **合并粘贴…**。拖动排序或反转顺序，去除重复项或空行，选择分隔符、Markdown 列表、编号列表或 JSON 数组。预览后可复制、粘贴或保存为卡片 |
| 逐项填写表单 | 面板收起时按 **⇧⌘C**，依次复制各项，在目标应用中每按一次 **⌘V** 粘贴一项。再次按 **⇧⌘C** 结束 |
| 用已有记录建立队列 | 在面板中多选卡片，选择 **… → 顺序粘贴**。可以反转队列或移除单项 |

<details>
<summary>查看快速粘贴编号和顺序粘贴队列</summary>

默认从最左侧显示超过一半的卡片开始编号。在 **设置 → 键盘快捷键** 关闭「从可见卡片开始编号」可改为始终从第一张开始。

![按住 Command 查看可见卡片的编号和时间](docs/images/quick-paste-zh.jpg)

<img src="docs/images/sequential-paste-zh.jpg" width="360" alt="顺序粘贴队列中的反转和移除按钮">

</details>

## 快捷键

| 默认快捷键 | 操作 |
| --- | --- |
| **⇧⌘V** / **⇧⌘C** | 呼出或收起面板 / 开始或结束顺序粘贴 |
| **⌘F** 或直接输入 | 搜索 |
| **← →** 或 **⇧Tab / Tab** | 上一张 / 下一张卡片 |
| **⌘点击** / **⇧点击** / **⌘A** | 增减选择 / 连续选择 / 全选当前视图 |
| **空格** | 打开或关闭预览 |
| **回车** / **⇧回车** | 粘贴 / 以纯文本粘贴 |
| **⌘K** / **⌘C** | 转换后粘贴 / 仅复制 |
| **⌘1–9** | 快速粘贴 |
| **⌘E** / **⌘R** | 编辑内容 / 重命名卡片 |
| **Delete** / **⌘Z** | 删除或移出收藏集 / 撤销 |
| **⇧⌘N** / **⌘← ⌘→** | 新建收藏集 / 切换收藏集 |
| **⌥⌘N** / **⌘T** | 新建智能收藏集 / 打开粘贴模板（开发版） |
| **⇧⌘M** / **⇧⌘K** | 合并多选内容 / 查看前后复制记录（开发版） |
| **⌘,** / **Esc** | 打开设置 / 返回或收起面板 |

<details>
<summary>自定义快捷键、外观和登录启动</summary>

在 **设置 → 键盘快捷键** 可更改呼出面板、顺序粘贴和切换收藏集的快捷键，以及快速粘贴和纯文本模式的修饰键。开发版还支持修改搜索、新建收藏集、粘贴模板、合并、转换、前后记录、编辑和重命名的面板快捷键。点击 × 可单独停用。

<img src="docs/images/settings-shortcuts-zh.jpg" width="720" alt="键盘快捷键与粘贴修饰键设置">

在 **设置 → 通用** 切换中文或英文、登录时打开、音效和卡片渐变背景。点击面板中 **…** 左侧的外观图标，可以在跟随系统、浅色和深色之间切换。

<img src="docs/images/settings-zh.jpg" width="720" alt="语言、外观、粘贴方式和历史保留设置">

</details>

## 隐私与备份

- **采集范围** — 选择 **… → 暂停采集** 可临时停止记录。在 **设置 → 隐私** 添加要忽略的应用。默认跳过来源应用标记为机密或瞬时的内容。部分应用不会标记敏感内容，建议把密码管理器等加入忽略列表。
- **网络与屏幕共享** — 历史和图片文字识别都在本机。卡片的「生成链接预览」默认关闭，开启后会访问目标网站，可能影响一次性链接。可关闭「在屏幕共享期间显示」，实际效果取决于系统和录屏工具。
- **保留时间** — 默认一个月，可在 **设置 → 通用** 改为一天、一周、一个月、一年或永久。固定到普通收藏集的卡片不按时间清理。智能收藏集沿用历史保留期。每张保留的卡片至少保留最近一次复制，较早的重复记录按保留期清理。没有条数、单条大小或总容量上限。
- **AI 工具** — MCP 默认关闭。在 **设置 → 智能** 中启用并授权后，客户端可只读访问历史文字与收藏集。连接配置包含凭证，持有者可以重复连接，直到你撤销授权。详见 [MCP 连接指南](docs/MCP.md)。

**备份或迁移前，请先退出 ClipShelf，再复制整个目录。**

```text
~/Library/Application Support/ClipShelf/
```

`history.plist` 是历史数据库，大块原始数据在 `history.plist.data` 中，单独复制数据库会遗漏原件。从 0.14.0 之前的版本升级时请预留额外空间。升级后的数据库无法由旧版读取，请保留升级前的副本。

## 终端命令

Homebrew 会自动安装这两个命令。它们可以独立运行，不修改原文件。

| 命令 | 用途 | 示例 |
| --- | --- | --- |
| `fcp [--] FILE...` | 复制一个或多个文件、文件夹的引用，再到 Finder 按 **⌘V**。粘贴前请保持原文件可访问 | `fcp "./设计草稿.png" ./assets` |
| `cpx [--] FILE` | 复制单个文本文件的完整内容，保留换行，再到编辑器按 **⌘V** | `cpx "./会议记录.md"` |

**`cpx`** 会自动识别文本编码，每次只接受一个文件。路径以 `-` 开头时使用 `fcp -- -filename.txt` 或 `cpx -- -filename.txt`。路径无效或文本读取失败时，命令保留原剪贴板并返回非零退出码。用 `fcp --help` 或 `cpx --help` 查看用法。

<details>
<summary>手动安装应用后启用终端命令</summary>

确认应用位于「应用程序」，并检查下列目标位置是否已有同名命令。

```sh
mkdir -p "$HOME/.local/bin"
ln -s /Applications/ClipShelf.app/Contents/MacOS/fcp "$HOME/.local/bin/fcp"
ln -s /Applications/ClipShelf.app/Contents/MacOS/cpx "$HOME/.local/bin/cpx"
```

若 `~/.local/bin` 不在 `PATH` 中，将 `export PATH="$HOME/.local/bin:$PATH"` 加入 `~/.zshrc`，然后打开新的终端窗口。安装位置改变后需要更新链接。

</details>

## 从源码构建

安装 macOS Command Line Tools 后，在仓库根目录运行 `swift build` 编译，运行 `swift test --no-parallel` 串行测试。如果工具链找不到 `TestingMacros`，可参考[验证记录](VALIDATION.md)中的 `-plugin-path` 用法。

打包正式版需要[项目的发布签名身份](signing/README.md)，仓库中的公钥证书无法单独用于签名。

```sh
./build.sh dist
lipo -archs dist/ClipShelf.app/Contents/MacOS/ClipShelf
```

默认生成签名的通用应用 `dist/ClipShelf.app`。单架构构建可用 `./build.sh dist arm64` 或 `./build.sh dist x86_64`。Intel 版已通过交叉编译和签名检查，尚未在 Intel 真机测试。

页面截图由[离屏渲染脚本](docs/screenshots/README.md)生成。所有内容均为独立示例，脚本不会截取桌面或读取系统剪贴板。
