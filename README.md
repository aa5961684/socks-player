# 袜子话术 · iOS App（免费 Apple ID 自签路线）

把网页版播放器包成一个真正的 iOS App（独立桌面图标、全屏、静音键也能出声、支持锁屏/后台继续播）。
用 **云端 macOS 机器** 编译出未签名 `.ipa`，再在 Windows 上用 **Sideloadly + 你自己的免费 Apple ID** 签名装进 iPhone。

> 免费 Apple ID 的限制：装到手机后 **每 7 天过期一次**，过期后重新用 Sideloadly 点一下 Start 即可（不用重新编译，保存好 ipa 就行）。同时最多 3 个自签 App。

---

# 路线 A：Azure DevOps（推荐，国内可直接打开）

GitHub 在国内经常打不开，改用微软的 Azure DevOps：网页中文界面、登录用微软账号、免费账号自带 macOS 构建机（每月 1800 分钟额度，按 macOS 倍率折算也够用十几次）。

## A1. 创建组织与项目（一次性，约 3 分钟）

1. 浏览器打开 **https://dev.azure.com** → 用微软账号登录（没有就点「创建」用任意邮箱/手机号注册一个 Outlook 账号）
2. 按提示 **Create new organization**（组织名随便取，全球唯一，例如 `xulimanhua`）→ Continue
3. **Create project**：
   - Project name：`socks-player`
   - Visibility：**Private**
   - 高级设置里 Version control 选 **Git**、Work item process 选 **Basic**（默认即可）→ Create
4. 进入项目 → 左侧 **Repos** → 点右上角 **Clone**，复制 **HTTPS** 地址，形如：
   `https://dev.azure.com/xulimanhua/socks-player/_git/socks-player`

## A2. 推送代码（一次性，约 1 分钟）

在 Git Bash 里执行（把地址换成你刚才复制的）：

```bash
cd "/d/桌面/许莉漫花6号音色_袜子话术_1223/iOS_App"
git remote add azure "https://dev.azure.com/<组织名>/socks-player/_git/socks-player"
git push -u azure main
```

第一次推送会弹出微软登录窗口（Git Credential Manager），用刚才的微软账号登录/授权即可。
（若弹出输入用户名密码：用户名填任意邮箱，密码去 Azure DevOps 右上角头像旁设置 → Personal access tokens 新建一个带 Code(Read & Write) 权限的 token。）

## A3. 建流水线并跑第一次构建（约 5 分钟）

1. 左侧 **Pipelines** → **New pipeline**（或 Create Pipeline）
2. Where is your code → 选 **Azure Repos Git**
3. 选中仓库 `socks-player`
4. Configure → 选 **Existing Azure Pipelines YAML file** → Branch 选 `main` → Path 下拉选 **`/azure-pipelines.yml`** → Continue
5. 点右上角 **Run**（旁边 ▼ 可先 Save）。页面会出现 4 个步骤依次打勾：
   - `1) 生成 Xcode 工程 (XcodeGen)`
   - `2) 编译未签名 App (xcodebuild)`
   - `3) 打包未签名 ipa`
   - `4) 发布 ipa 制品`
6. 跑完后，在本次运行页面找 **Artifacts**（或「已发布的制品 / 1 published」）→ 点 `SocksPlayer-unsigned-ipa` → 下载 zip → 解压得到 **`SocksPlayer-unsigned.ipa`**

以后想重新编：Pipelines → 该流水线 → **Run pipeline**；改代码 push 到 main 也会自动触发。

---

# 路线 B：GitHub Actions（能打开 GitHub 时可用，已内置）

工程里同时带了 `.github/workflows/build-ipa.yml`，若你的网络能上 GitHub：

1. github.com 新建 **Public** 空仓库（不要勾选初始化文件）
2. `git remote add origin https://github.com/<用户名>/socks-player.git && git push -u origin main`
3. 仓库 **Actions** → `Build iOS IPA` 等变绿 → 页面底部 **Artifacts** 下载 `SocksPlayer-unsigned-ipa.zip`

> 打不开 GitHub 时可试装 **Watt Toolkit**（微软商店/官网可下，勾选 GitHub 加速）后再走路线 B；或者直接用路线 A。

---

# 装到 iPhone（两条路线通用，一次性约 5 分钟）

1. **装驱动**：Microsoft Store 安装「**Apple 设备**」（Apple Devices），打开并用数据线连 iPhone，手机上点「信任」。
2. **装签名工具**：https://sideloadly.io 下载 Windows 版并安装。
3. **装 IPA**：打开 Sideloadly，把 `SocksPlayer-unsigned.ipa` 拖进窗口 → `Apple ID` 填你的免费 Apple ID → 点 **Start** → 按提示输入 Apple ID 密码和双重认证验证码 → 等进度条完成。
4. **信任应用**：iPhone 设置 → 通用 → VPN 与设备管理 → 开发者 App → 点你的 Apple ID → 信任。
   （首次装自签应用，iPhone 可能要求到 设置 → 隐私与安全性 里打开「开发者模式」并重启一次。）
5. 回桌面，点「**袜子话术**」图标即可。

### 7 天后过期怎么办
打开 Sideloadly，把同一个 `SocksPlayer-unsigned.ipa` 再拖进去 → Start → 完成。**ipa 文件别删。**
想彻底摆脱 7 天限制，之后再换 Apple Developer 账号（$99/年，签一次 1 年有效 / 可走 TestFlight），工程不用改。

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

改完提交并 push（`git add -A && git commit -m "update" && git push`），重新跑流水线出新 ipa，再用 Sideloadly 覆盖安装。

## 排错

- 流水线某一步报红：把红色步骤的日志发给助手，直接改工程。
- Azure 提示没有并行作业/额度不足：项目设置里确认是 Private 项目免费层，或改用 GitHub 路线。
- Sideloadly 报 Bundle ID 冲突：改 `project.yml` 的 `PRODUCT_BUNDLE_IDENTIFIER` 为别的唯一值（如 `com.xulimanhua.socks.player`），重新构建。
- 本工程零第三方依赖：SwiftUI + WKWebView 壳 + 本地离线 HTML 与 27 个 mp3，全部打进 App，**不需要联网、不需要服务器**。
