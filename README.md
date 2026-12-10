# 纪念日 · Countdown

一款对标热门纪念日 / 倒数日 App（倒数日 Days Matter 等）的 iOS 原生应用，SwiftUI 实现，iOS 16+。

---

## ⭐ TrollStore 用户：三步拿到 IPA（不需要 Mac、不需要开发者账号）

TrollStore 能装 **unsigned（未签名）的 IPA** 并永久签名，所以走云端免费构建最省事：

### 第 1 步：把工程推到 GitHub

```bash
cd Countdown
git init
git add .
git commit -m "纪念日 iOS"
git branch -M main
git remote add origin https://github.com/你的用户名/Countdown.git
git push -u origin main
```

### 第 2 步：云端一键构建

进 GitHub 仓库 → **Actions** 标签 → 左侧选 **Build Unsigned IPA (TrollStore)** → 点 **Run workflow** → 绿色 **Run workflow** 确认。

等 2~4 分钟，云端 macOS 会自动编译出 unsigned IPA（已配好 `.github/workflows/build-ipa.yml`）。

### 第 3 步：下载并用 TrollStore 安装

构建完成后，在 Actions 页最底部 **Artifacts** 下载 `Countdown-TrollStore-ipa`，解压得到 `Countdown-TrollStore.ipa`，用 TrollStore 打开安装即可。

> 有 Mac 的话更快：直接跑 `bash build_ipa.sh`，同目录生成 `Countdown-TrollStore.ipa`。
>
> 关于小组件数据共享（App Group）：TrollStore 安装后若想让小组件读到主 App 的数据，在 TrollStore 里给「纪念日」App 手动补一个 entitlement `com.apple.security.application-groups`（值为 `group.com.dsh.countdown`）。不补也能用，App 本体完全正常，只是小组件显示占位。

---

## 功能一览

| 功能 | 说明 |
|------|------|
| 倒数日 / 纪念日 | 一个事件两种模式：还剩 X 天，或已经第 X 天 |
| 农历日期 | 支持农历生日 / 纪念日，列表与详情显示农历 |
| 每年重复 | 生日、节日、纪念日自动顺延到下一次 |
| 自定义分类 | 内置 8 类 + 自定义名称 / 颜色 / 图标 |
| 置顶 | 重要事件置顶显示 |
| 提醒通知 | 当天 / 提前 1·3·7·30 天，提醒时刻可自定义 |
| 首页概览卡 | 顶部大卡片展示最近的事件 |
| 搜索 | 按名称 / 分类 / 备注搜索 |
| 排序 | 按日期 / 剩余天数 / 创建时间 |
| 桌面小组件 | 小 / 中 / 大三种尺寸 |
| 锁屏小组件 | 圆形 + 矩形两种 |
| 分享卡片 | 一键生成精美图片分享 |
| 数据备份 | 导出 / 导入 JSON |
| 深色模式 | 自动跟随系统 |

## 目录结构

```
Countdown/
├── Countdown.xcodeproj          # Xcode 工程（含共享 Scheme）
├── Countdown/                   # 主 App
│   ├── CountdownApp.swift
│   ├── ContentView.swift
│   ├── Models/                  # 数据模型与存储
│   ├── Views/                   # 界面
│   ├── Services/                # 通知 / 农历 / 分享 / 备份
│   └── Assets.xcassets          # 图标与资源
└── CountdownWidget/             # 小组件扩展
    ├── Widget/
    └── WidgetAssets.xcassets
```

---

## 一、用 Xcode 打开并运行

1. 安装 Xcode（App Store，需 macOS）。
2. 双击 `Countdown.xcodeproj` 打开。
3. 选中 `Countdown` target → Signing & Capabilities：
   - 勾选 **Automatically manage signing**；
   - **Team** 选择你的 Apple ID 团队（没有就去 Xcode → Settings → Accounts 登录一个 Apple ID，会生成「Personal Team」）。
   - 把两个 target 的 `Bundle Identifier` 改成你自己的（默认 `com.dsh.countdown`，避免与他人冲突）。
4. 选择真机设备，点 ▶ 运行。首次运行会提示信任开发者：设置 → 通用 → VPN 与设备管理 → 信任。

### 关于 App Group（小组件共享数据）

默认启用了 `group.com.dsh.countdown` 供 App 与小组件共享数据。

- **付费开发者账号（$99/年）**：在 Signing & Capabilities 里给两个 target 都添加 `App Groups` 能力，勾选 `group.com.dsh.countdown`，小组件即可正常显示数据。
- **免费 Personal Team（7 天签名）**：App Group 不可用，此时 **App 本体完全可用**，小组件会显示占位（读不到数据）。如需在免费签名下直接编译不报错，见下文「免费签名下的降级方案」。

---

## 二、导出 IPA

### 方法 A：Xcode 图形界面

1. 菜单栏选择 **Product → Archive**（目标选 `Any iOS Device (arm64)`）。
2. 归档完成后在 Organizer 里选中刚生成的 Archive。
3. 点 **Distribute App → Custom → Export**，选 `Release Testing`（Ad Hoc）或 `Development`。
4. 完成后即得到 `.ipa` 文件。

### 方法 B：命令行（更快，推荐）

```bash
cd /path/to/Countdown

# 1) 归档（把 TEAM_ID 换成你自己的，见 Xcode 里 Signing 的 Team）
xcodebuild -project Countdown.xcodeproj \
  -scheme Countdown \
  -configuration Release \
  -archivePath build/Countdown.xcarchive \
  -destination "generic/platform=iOS" \
  DEVELOPMENT_TEAM=你的TEAMID \
  CODE_SIGN_STYLE=Automatic \
  archive

# 2) 导出 IPA（使用 Xcode 内置的导出，需 Developer 账号；免费账号见下方说明）
xcodebuild -exportArchive \
  -archivePath build/Countdown.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/
```

`ExportOptions.plist`（放在工程根目录）：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>ad-hoc</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>stripSwiftSymbols</key>
    <true/>
    <key>compileBitcode</key>
    <false/>
</dict>
</plist>
```

> 免费 Personal Team 只能导出 Development 签名（7 天有效），把 `method` 改成 `development`。

### 得到 IPA 后如何装到 iPhone（三种方式）

**方式 1：Xcode 直接装（最简单，免费）**
手机连 Mac，Xcode 里选你的手机直接运行，App 直接装上去。

**方式 2：爱思助手 / 沙漏（免费签名）**
- 把 `.ipa` 拖进「爱思助手」→ 工具箱 → IPA 签名，用你的 Apple ID 签一个个人证书；
- 然后「安装应用」到手机。

**方式 3：AltStore / SideStore（免续签的思路，需电脑配合）**
- 用 AltStore 侧载该 IPA，每 7 天在电脑上刷新一次。

**方式 4：TrollStore（仅限支持的 iOS 版本，永久签名）**
- 若你的 iPhone 在 TrollStore 支持范围内，可永久安装、无需续签。

---

## 三、免费 Personal Team 的降级方案（可选项）

如果你用的是免费 Apple ID，且不想折腾 App Group，可去掉小组件共享，让两个 target 单独编译：

1. 删除两个 target 的 `CODE_SIGN_ENTITLEMENTS`（或把 entitlements 文件内容清空）。
2. 代码里 `UserDefaults(suiteName:)` 会自动回退到本地存储（已内置此逻辑），App 数据正常，小组件显示占位。

更彻底的做法（只保留主 App、去掉小组件）：删掉 `CountdownWidget` target、`Countdown/EventListView.swift` 无依赖关系不受影响。但这会失去小组件功能，不推荐。

---

## 四、常见问题

- **打开报「Signing requires a development team」**：Signing & Capabilities 里选一个 Team。
- **小组件不显示数据**：确认两个 target 都开了 App Group，且 `group.com.dsh.countdown` 一致；付费账号才支持。
- **想要上架 App Store**：改 Bundle ID、补 App 图标各尺寸、`method` 用 `app-store-connect`。
- **图标替换**：直接替换 `Countdown/Assets.xcassets/AppIcon.appiconset/AppIcon.png`（1024×1024）。
