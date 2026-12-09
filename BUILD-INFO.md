# Orange Cloud 源码备份 + 构建记录

备份时间：2026-12-10 06:56 (UTC+8)
备份主机：archlinux 7.3.5-arch1 (x86_64, 16 核)

## 1. 源码

| 项 | 值 |
|---|---|
| 上游 | https://github.com/chen2he/orange-cloud.git |
| 分支 | `main` |
| Commit | `37fa62bc776e355087dff362dfdfd1fc0a71a0f8` |
| 提交标题 | `Merge pull request #174 from chen2he/docs/readme-google-play` |
| 历史 | 完整（459 commits，非浅克隆） |
| 工作树状态 | 干净（`git status --porcelain` 为空） |
| 版本 | versionCode 28 / versionName 2.2.0 |

两份等价备份：

- `orange-cloud-src-37fa62b.tar.zst` — 整棵源码树**含 `.git`**，解包即得可用的 git 仓库（排除 `apps/android/app/build`、`apps/android/build`、`apps/android/.gradle`、`apps/android/local.properties`）。
- `orange-cloud-37fa62b.bundle` — 纯 git bundle（`--all`），体积更小，可用 `git bundle verify` 自校验。

恢复：

```bash
# 方式 A：直接解包（推荐，含 .git，解完就能 git log / 编）
tar -I zstd -xf orange-cloud-src-37fa62b.tar.zst
cd orange-cloud && git status && git log --oneline -1

# 方式 B：从 bundle 克隆（只留历史，工作树按 HEAD 检出）
git bundle verify orange-cloud-37fa62b.bundle
git clone orange-cloud-37fa62b.bundle orange-cloud
```

## 2. 构建工具链

Windows/macOS 之外的 Linux 环境是本机自建（无 root），全部装在工作区 `toolchain/`：

| 组件 | 版本 | 来源 |
|---|---|---|
| JDK | Temurin 21.0.13.1+2 LTS | `api.adoptium.net` tarball |
| Gradle | 9.5.0 | 腾讯镜像 `mirrors.cloud.tencent.com/gradle/`（`services.gradle.org` 直连 TLS 被重置） |
| Android SDK Platform | android-36 | `sdkmanager` |
| Build-Tools | 36.0.0 | `sdkmanager` |
| Platform-Tools | 37.0.3 | `sdkmanager` |
| AGP | 9.3.2 | `dl.google.com/dl/android/maven2` |
| Kotlin | 2.3.21 | mavenCentral |
| KSP | 2.3.11 | mavenCentral |
| Hilt | 2.60.1 | mavenCentral |
| compileSdk / targetSdk / minSdk | 36 / 36 / 26 | — |

重建环境（Linux，无 root）：

```bash
# JDK
curl -L -o jdk21.tar.gz "https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jdk/hotspot/normal/eclipse?project=jdk"
mkdir -p jdk && tar xzf jdk21.tar.gz -C jdk --strip-components=1
export JAVA_HOME="$PWD/jdk"

# Android SDK
curl -L -o cmdline-tools.zip https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip
unzip -q cmdline-tools.zip -d /tmp/ct && mkdir -p sdk/cmdline-tools && mv /tmp/ct/cmdline-tools sdk/cmdline-tools/latest
yes | sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root="$PWD/sdk" --licenses
sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root="$PWD/sdk" platform-tools platforms\;android-36 build-tools\;36.0.0

# Gradle（直连失败时走镜像）
curl -L -o gradle.zip https://mirrors.cloud.tencent.com/gradle/gradle-9.5.0-bin.zip
unzip -q gradle.zip
```

`apps/android/local.properties` 不入库，需自己写：

```properties
sdk.dir=/绝对路径/toolchain/sdk
```

## 3. 三条构建命令（实测通过）

```bash
cd apps/android
export JAVA_HOME=.../toolchain/jdk ANDROID_HOME=.../toolchain/sdk
export GRADLE_USER_HOME=.../toolchain/gradle-home

# ① 官方 direct 渠道（release，R8 压缩，无 keystore → 未签名）
gradle :app:assembleDirectRelease                      # 5m47s（首次，含依赖下载）

# ② oss 风味 + 注入官方 OAuth Client → Pro 恒真且可登录
gradle :app:assembleOssRelease \
  -POAUTH_CLIENT_ID=102240eb9095a1965ee11813ef4788cd   # 1m48s（增量）

# ③ 签名（项目不带 keystore，release 退化为 unsigned）
BT=.../toolchain/sdk/build-tools/36.0.0
$BT/zipalign -p -f 4 app-*-unsigned.apk aligned.apk
$BT/apksigner sign --ks self-build.jks --ks-key-alias orangecloud \
  --ks-pass pass:orangecloud --key-pass pass:orangecloud \
  --v2-signing-enabled true --v3-signing-enabled true --min-sdk-version 26 \
  --out signed.apk aligned.apk
```

## 4. 签名密钥（重要：续编必须用同一把）

`signing/self-build.jks`（PKCS12，自建 4096 位 RSA，有效期 10000 天）

| 项 | 值 |
|---|---|
| alias | `orangecloud` |
| storepass / keypass | `orangecloud` |
| 证书 SHA-256 | `37:06:FE:B6:E3:BF:6C:34:39:BF:06:5B:87:FB:B0:35:12:43:C8:9E:AB:4F:D3:D3:AF:AC:DF:05:A3:6F:21:57` |

自编译包要能**覆盖升级**，后续每次重编都必须拿这把 key 签；换 key 只能卸载重装。

## 5. APK 清单

| 文件 | 包名 | 版本 | 签名者 | SHA-256 |
|---|---|---|---|---|
| `apk/OrangeCloud-2.2.0-direct-official.apk` | `jiamin.chen.orangecloud.direct` | 2.2.0-direct (28) | 官方 `d4ced5de…620efb` | `6de32b5ff4c58275b6dbfe2fd7a43e02d1188d259bfd6c15c1556e6cba7bce4e` |
| `apk/OrangeCloud-2.2.0-direct-selfbuilt.apk` | `jiamin.chen.orangecloud.direct` | 2.2.0-direct (28) | 自签 `3706feb6…6f2157` | `426dedbc1c664fca2f7e4618c32ef8410cb74870df4784bc4b236052de625d39` |
| `apk/OrangeCloud-2.2.0-oss-unlocked.apk` | `jiamin.chen.orangecloud.oss` | 2.2.0-oss (28) | 自签 `3706feb6…6f2157` | `4a62b2d4b3a7160667959179c12250969b1a6877fe5e4e1ab72a393168657a44` |

- `official` = 仓库自带 `apps/web/public/orange-cloud.apk`，官方 direct 密钥，支持应用内更新。
- `selfbuilt` = 源码编的 direct 版，与 official **同包名不同签名**，装前必须卸载 official。
- `oss-unlocked` = oss 风味 + 官方 OAuth Client，`EntitlementStore.isPro` 编译期恒真（Pro 全解锁），包名带 `.oss`，可与 official 共存；无 FCM 推送、不弹更新。

`apk/latest.json` 是上游更新清单快照（versionCode 28 / 2.2.0），可对照检查是否有新版。

## 6. 校验

```bash
sha256sum -c SHA256SUMS
```
