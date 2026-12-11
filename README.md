# Orange Cloud — 私有备份

上游：https://github.com/chen2he/orange-cloud （MIT/Apache 见 LICENSE，商标见 TRADEMARK.md）

## 分支布局

| 分支 | 内容 |
|---|---|
| `main` | 源码镜像，完整 459 commits，HEAD = `37fa62bc776e355087dff362dfdfd1fc0a71a0f8`（v2.2.0 / versionCode 28，2026-12-10 快照） |
| `backup-artifacts` | 构建产物：3 个 APK、自签密钥、构建记录、校验和 |

## 恢复

```bash
# 源码（含全部历史）
git clone <this-repo> && cd <this-repo>
git log --oneline -1          # 应为 37fa62b
git rev-list --count HEAD     # 459

# 构建产物
git checkout backup-artifacts
sha256sum -c SHA256SUMS
```

## 构建产物说明

| 文件 | 包名 | 签名 | 用途 |
|---|---|---|---|
| `apk/OrangeCloud-2.2.0-direct-official.apk` | `jiamin.chen.orangecloud.direct` | 官方 `d4ced5de…620efb` | 官方直发包，支持应用内更新 |
| `apk/OrangeCloud-2.2.0-direct-selfbuilt.apk` | `jiamin.chen.orangecloud.direct` | 自签 `3706feb6…6f2157` | 源码编译的 direct 版，与 official 同包名不同签名，装前需卸载 |
| `apk/OrangeCloud-2.2.0-oss-unlocked.apk` | `jiamin.chen.orangecloud.oss` | 自签 `3706feb6…6f2157` | oss 风味 + 官方 OAuth Client，Pro 全解锁，可与 official 共存 |

`apk/latest.json` = 上游更新清单快照（versionCode 28）。

## 签名密钥

`signing/self-build.jks`，alias `orangecloud`，storepass/keypass 均为 `orangecloud`，
证书 SHA-256 `37:06:FE:B6:E3:BF:6C:34:39:BF:06:5B:87:FB:B0:35:12:43:C8:9E:AB:4F:D3:D3:AF:AC:DF:05:A3:6F:21:57`。

⚠️ 后续重编必须用同一把 key 签名，否则手机上只能卸载重装（登录态与本地数据全丢）。

## 环境与构建命令

见 `BUILD-INFO.md`：JDK 21 / Gradle 9.5.0 / SDK 36 / build-tools 36.0.0 / AGP 9.3.2 / Kotlin 2.3.21，
含从零搭环境与三条构建命令。

> **许可**：上游采用 *Commons Clause* 许可证 —— 允许使用、修改、分发，但**禁止售卖**（禁止以收费方式提供本软件）。
> 名称与标识受上游 `TRADEMARK.md` 约束。本仓库是源码镜像 + 个人构建产物存档，不提供任何商业分发。

> ⚠️ `signing/self-build.jks` 的密码是公开的（`orangecloud`），仅用于本地构建产物之间的签名一致性，**不构成任何信任背书**；
> 任何持有该文件的人都能签出同包名的 APK。安装前请核对 SHA-256，不要从第三方来源安装本项目的同名包。

> **密钥策略（2026-12-11 决定）**：维持现状、暂不轮换 —— 本仓库产物仅供自用。
> 一旦要对外分发或上架，先换新密钥重签三个 APK 并替换 release 资产（已装设备需卸载重装），再公布新证书指纹。
