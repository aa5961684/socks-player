# 袜子话术 · iOS App（免费 Apple ID 自签路线）

把网页版播放器包成一个真正的 iOS App（独立桌面图标、全屏、静音键也能出声、支持锁屏/后台继续播）。
本工程用 **GitHub Actions 的 macOS 云端机器** 编译出未签名 `.ipa`，再在 Windows 上用 **Sideloadly + 你自己的免费 Apple ID** 签名装进 iPhone。

> 免费 Apple ID 的限制：装到手机后 **每 7 天过期一次**，过期后重新用 Sideloadly 点一下 Start 即可（不用重新编译，保存好 ipa 就行）。同时最多 3 个自签 App。

---

## 一、把工程推到 GitHub（一次性，约 2 分钟）

工程目录里已经做好本地 git 提交，你只需要建一个仓库并 push：

1. 打开 https://github.com → 右上角 `+` → **New repository**
   - Repository name 随便填，例如 `socks-player`
   - 选 **Public**（公有仓库的 macOS 构建分钟数完全免费）
   - 不要勾选任何初始化文件（README/.gitignore 都不要）→ Create repository
2. 在本机打开「终端 / Git Bash」，执行（把 `<你的用户名>` 换成你的 GitHub 用户名）：

```bash
cd "/d/桌面/许莉漫花6号音色_袜子话术_1223/iOS_App"
git remote add origin https://github.com/<你的用户名>/socks-player.git
git push -u origin main
```

推送时会弹出登录：用浏览器授权，或输入 GitHub 用户名 + Personal Access Token（GitHub → Settings → Developer settings → Personal access tokens → 勾选 `repo`）。

## 二、等云端自动编译（约 3–5 分钟）

1. 打开仓库页面 → 顶部 **Actions** → 点进 `Build iOS IPA` 的运行记录
2. 等待变绿（`Build (unsigned, arm64)`、`Package unsigned IPA` 都打勾）
3. 在该次运行页面最下方 **Artifacts** 下载 `SocksPlayer-unsigned-ipa.zip`，解压得到 **`SocksPlayer-unsigned.ipa`**

> 如果 Actions 页面提示需要启用：仓库 Settings → Actions → General → 选 Allow all actions → Save。
> 以后想重新编译：Actions → Build iOS IPA → Run workflow 即可；推送代码也会自动触发。

## 三、Windows 上用免费 Apple ID 安装到 iPhone（一次性，约 5 分钟）

1. **装驱动**：Microsoft Store 搜索安装「**Apple 设备**」（Apple Devices），打开它，用数据线连 iPhone，手机上点「信任」。
2. **装签名工具**：https://sideloadly.io 下载 Windows 版并安装。
3. **装 IPA**：
   - 打开 Sideloadly，把 `SocksPlayer-unsigned.ipa` 拖进窗口
   - `Apple ID` 一栏填你的 Apple ID（免费账号即可，不用开发者账号）
   - 点 **Start**，按提示输入 Apple ID 密码和双重认证验证码，等待进度条完成
4. **信任应用**：iPhone 设置 → 通用 → VPN 与设备管理 → 开发者 App → 点你的 Apple ID → 信任
   （首次装自签应用时，iPhone 可能会要求到 设置 → 隐私与安全性 里打开「开发者模式」并重启一次。）
5. 回到桌面，点「**袜子话术**」图标即可使用。

### 7 天后过期了怎么办
打开 Sideloadly，把同一个 `SocksPlayer-unsigned.ipa` 再拖进去（Apple ID 已记住）→ Start → 完成。
**App 里的设置不受影响；ipa 文件别删。** 想彻底摆脱 7 天限制，后面可以改成 Apple Developer 账号（$99/年，签一次 1 年有效 / 可走 TestFlight），工程不用改。

---

## 功能（与网页版一致）

- A–F 六段，段内永远按 1→N 顺序
- 板块切换方式：**顺序**（A→F 连播，F 播完停）/ **随机**（段间随机，段内顺序）/ **循环**（当前段循环）
- 暂停 = 当前这一句播完才停，继续时自动接下一句
- App 额外能力：独立图标、全屏、竖屏、静音键开启也出声、直播时屏幕常亮、切后台/锁屏会继续播（系统弹窗/来电打断后回 App 点继续即可）

## 改内容 / 改名字

| 想改什么 | 改哪里 |
|---|---|
| 句子文本、播放逻辑 | `SocksPlayer/Web/player.html` |
| 换音频 | 替换 `SocksPlayer/Web/*.mp3`（文件名保持 A1.mp3 … F5.mp3） |
| App 桌面名称、Bundle ID、版本号 | `project.yml` 里的 `INFOPLIST_KEY_CFBundleDisplayName` / `PRODUCT_BUNDLE_IDENTIFIER` / `CURRENT_PROJECT_VERSION` |
| 图标 | 替换 `SocksPlayer/Assets.xcassets/AppIcon.appiconset/AppIcon.png`（1024×1024 PNG） |

改完 `git add -A && git commit -m "update" && git push`，等 Actions 出新 ipa，再 Sideloadly 覆盖安装即可。

## 上架 App Store（可选，以后想做再看）

需要 Apple Developer Program（$99/年）：在 Xcode 里给 target 选 Team、用自动签名 archive 上传 App Store Connect，再提交审核（需要隐私政策、截图等）。本工程可作为起点；纯本地离线播放器不收集任何数据。

## 备注 / 排错

- 第一次云端构建若失败，把 Actions 里红色步骤的日志发给助手，直接改工程。
- 若 Sideloadly 报 Bundle ID 冲突：改 `project.yml` 的 `PRODUCT_BUNDLE_IDENTIFIER` 为别的唯一值（如 `com.xulimanhua.socks.player`），重新构建。
- 本工程不含任何第三方依赖：SwiftUI + WKWebView 壳 + 本地离线 HTML 与 27 个 mp3，全部打包在 App 内，**不需要联网、不需要服务器**。
