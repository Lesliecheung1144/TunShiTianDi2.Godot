# 《吞食天地 II · 诸葛孔明传》HD-2D iOS 版（未签名 IPA）

> 本文档说明本仓库 iOS 构建的用途、安装方式、适配细节以及自行编译的方法。

## 项目说明

本仓库是上游 [Quantum-Links/TunShiTianDi2.Godot](https://github.com/Quantum-Links/TunShiTianDi2.Godot)（作者：林克斯）的 **iOS 编译 fork**。上游是一个非官方同人作品。

- 同步上游最新版本（当前 **1.0.5**）
- 仅添加 iOS 适配相关改动，**不修改**玩法、剧情与数值

## 安装方式

本仓库产出的 IPA **未签名**，请任选一种方式安装：

1. **LiveContainer**（推荐）：导入未签名 IPA 直接运行，不占用签名位
2. **AltStore / SideStore**：使用自签方式安装
3. 其他支持自签的工具（如 Sideloadly、爱思助手签名等）

系统要求：

- 最低 **iOS 14**
- **iPhone / iPad 通用**
- **横屏**显示

## 分辨率适配

- 虚拟摇杆与 A/B 按键按**安全区**排布，避让刘海、灵动岛与 Home 条
- 宽屏设备**延展两侧视野**，不裁切画面
- iPad 4:3 布局已适配

## 自行编译

### 通过 GitHub Actions

仓库已配置 `.github/workflows/build-ios.yml`：

- 支持 `workflow_dispatch` **手动触发**
- 推送到主分支时**自动编译**
- 编译产物在 Actions 的 **artifact** 中下载

### 本地编译（macOS）

前置要求：

- **Godot 4.8** 及对应的 **iOS 导出模板**

步骤：

1. 先生成 iOS 图标：
   ```bash
   python3 tools/make_ios_icons.py
   ```
2. 使用 Godot 导出 **iOS preset**，得到 Xcode 工程
3. 在 macOS 上用 `xcodebuild` 打包（关闭代码签名）得到未签名 IPA

## 改动清单

- `touch_layout.gd`：两处平台判断增加 `ios`
- `export_presets.cfg`：新增 iOS export preset
- `tools/make_ios_icons.py`：从安卓 adaptive 图标生成 iOS 所需 PNG 图标
- `.github/workflows/build-ios.yml`：CI 自动构建 iOS IPA

## 致谢与版权

- 感谢 **林克斯** 创作并开源上游项目，没有上游就没有本 iOS 版
- 代码采用 **0BSD** 许可
- 游戏素材、原作及汉化内容、音乐、字库等权利归各自权利人所有
- 本项目为**非官方同人**作品，**请勿用于商业用途**

## 已知未验

- 帧率、音频、存档需**真机验证**（发布前删除此行或更新）
