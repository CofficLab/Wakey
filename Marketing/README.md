# 营销素材

## README 插图

README 顶部的横幅同样用 HTML/CSS 复刻界面，再由无头 Chrome 截图：

- `src/readme/en.html`、`src/readme/zh.html` — 两种语言的页面（左侧文案、Mac 菜单栏弹窗、iPhone 提醒页）
- `src/shared/readme.css` — 横幅版式；Mac 窗口与 iPhone 界面复用 `poster.css` 与 `poster.js` 的 `renderWakey`
- `ReadmeImages/render.sh` — 渲染脚本，输出到仓库的 `docs/`：

| 文件 | 用于 |
| --- | --- |
| `docs/readme-preview-en.webp` | [README.md](../README.md) |
| `docs/readme-preview-zh.webp` | [README_zh.md](../README_zh.md) |

页面按 1400 × 700 的 CSS 画布排版，渲染时以 2 倍缩放截图为 2800 × 1400 的 PNG，再转码为 WebP（`cwebp -q 90`，缺失时回退 `sips`）。

```sh
cd Marketing/ReadmeImages
./render.sh
```

依赖 Google Chrome。

## App Store 截图

海报源文件位于 `src/`（静态 HTML/CSS 复刻应用界面），`AppStoreScreenshots/render.sh` 用无头 Chrome 将其截图为 App Store 宣传图。支持简体中文、繁体中文、英文三种语言。Mac 每种语言 6 张，iPhone 与 iPad 每种语言 4 张（防休眠仅限 Mac，移动端不上架该功能）：

1. `01-intro` 总览（Mac 菜单栏弹窗 / 移动端首屏）
2. `02-caffeinate` 防休眠（仅 Mac）
3. `03-eyecare` 护眼提醒
4. `04-stretch` 活动提醒
5. `05-hydration` 补水提醒
6. `06-pro` Wakey Pro（仅 Mac）

### 输出目录与尺寸

| 目录 | 平台 | 尺寸 | App Store Connect 槽位 |
| --- | --- | --- | --- |
| `iphone-<lang>/` | iPhone | 1320 × 2868 | iPhone 6.9″ |
| `ipad-<lang>/` | iPad | 2064 × 2752 | iPad 13″ |
| `mac-<lang>/` | Mac | 2880 × 1800 | Mac |

`<lang>` 为 `hans`、`hant`、`en` 之一。

页面按 CSS 画布排版（iPhone 660 × 1434、iPad 1032 × 1376、Mac 960 × 600），渲染时分别以 2× / 2× / 3× 缩放输出目标尺寸。输出目录已加入 `.gitignore`，需要时本地渲染。

### 渲染

```sh
cd Marketing/AppStoreScreenshots
./render.sh
```

依赖 Google Chrome。

## 界面语言与文案

海报模拟的界面文案（插件弹窗、移动端标签栏、通知横幅、Wakey Pro 购买页）取自插件真实 xcstrings，目前仅简体中文、繁体中文、英文三种语言，存放在 `src/shared/poster.js` 的 `PACKS`。应用本体虽声明 8 种商店语言（ja、ko、es、fr、de 等），但插件界面尚未覆盖这些语言，为避免虚构界面文案，海报只做上述三种语言。海报标题与卖点文案（各页头部）写在每张 HTML 内。

## 源文件（`src/`）

- `src/<lang>/{mac,iphone,ipad}/` — 各语言 × 平台的页面
- `src/readme/{en,zh}.html` — README 横幅页面（配合 `src/shared/readme.css`）
- `src/shared/poster.css` — 共用海报样式（含 iPhone / iPad / Mac 三种画布、设备外壳与每功能主题色）
- `src/shared/poster.js` — 界面 HTML 模拟器；界面文案按语言存放在 `PACKS`，支持菜单栏、防休眠、三个提醒弹窗、移动端提醒页与 Pro 购买页视图
- `src/assets/wakey-icon.png` — 应用图标（品牌行与通知横幅）

新增一张海报：在各语言的 `src/<lang>/<platform>/` 下添加同名 HTML，并把文件名加进 `render.sh` 对应平台的 `*_posters` 数组。

## App Store 元数据

`AppStoreMetadata/` 存放各语言的商店文案（名称、副标题、关键词、宣传文本、描述）：[zh-Hans.md](AppStoreMetadata/zh-Hans.md)、[zh-Hant.md](AppStoreMetadata/zh-Hant.md)、[en.md](AppStoreMetadata/en.md)。
