# 《吞食天地 II · 诸葛孔明传》HD-2D iOS 版（未签名 IPA）

> 本仓库是上游 [Quantum-Links/TunShiTianDi2.Godot](https://github.com/Quantum-Links/TunShiTianDi2.Godot)（作者：林克斯）的 iOS 编译 fork，同步上游 1.0.5，仅添加 iOS 适配与低系统兼容改动，不修改玩法、剧情与数值。非官方同人作品，请勿商用。

## 选包下载

前往 [正式 Release v1.0.5-ios](https://github.com/Lesliecheung1144/TunShiTianDi2.Godot/releases/tag/v1.0.5-ios) 按系统选包：

- **iOS 17 及以上** → 原版 `TunShiTianDi2-unsigned.ipa`（完整原版画面效果）
- **iOS 17 以下** → 兼容版 `TunShiTianDi2-unsigned-legacy.ipa`（见下方说明）
- 任何系统若原版出现水面条纹、正俯视地面消失等花屏，可换兼容版试试。两包包名相同，覆盖安装存档通用。最低 iOS 14，iPhone / iPad 通用，横屏。

## 安装方式（三选一）

1. **LiveContainer（不用签名，推荐）**：导入未签名 IPA 直接运行，不占用签名位。
2. **TrollStore（巨魔）**：直接安装，永久有效不掉签（需设备系统支持巨魔）。
3. **签名工具**：AltStore / SideStore 或其他签名软件自签安装；免费账号签名 7 天到期需续签，并占用一个签名位。

## 兼容版说明（重要）

为修复低版本 iOS（已收到 iOS 15.5、16.6.1 反馈）城内水面条纹、正俯视地面消失等问题，我们对原版画面效果做了修改：

- 水面改为纯公式波光，不再有房屋倒影；
- 地面砍掉云影与软阴影遮罩；
- 整体画面比原版素一些，属兼容取舍。

**测试局限**：我们手头没有低版本 iOS 设备，无法充分实测。兼容版经两位反馈用户多轮协助复测后定版，但仍可能有个别异常。低系统用户请自行斟酌使用，欢迎反馈，但后续不再专门为低系统适配。特别感谢两位反馈用户（iPhone 14 / iOS 16.6.1、iPhone 13 / iOS 15.5）多轮截图协助。

## 分辨率适配

- 虚拟摇杆与 A/B 按键按安全区排布，避让刘海、灵动岛与 Home 条；
- 宽屏设备延展两侧视野，不裁切画面；iPad 4:3 布局已适配。

## 自行编译

仓库已配置 `.github/workflows/build-ios.yml`（手动触发或推送主分支自动编译，产物在 Actions artifact 下载）。本地编译需 macOS + Godot 4.8 与 iOS 导出模板：先 `python3 tools/make_ios_icons.py` 生成图标，再导出 iOS preset 得到 Xcode 工程，`xcodebuild` 关签名打包。

## 致谢与版权

- 感谢林克斯创作并开源上游项目，没有上游就没有本 iOS 版；
- 代码采用 0BSD 许可；游戏素材、原作及汉化内容、音乐、字库等权利归各自权利人所有；
- 本项目为非官方同人作品，请勿用于商业用途。
