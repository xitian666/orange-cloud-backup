#!/usr/bin/env bash
# 校验并恢复备份。用法：./restore.sh [目标目录]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$PWD/orange-cloud-restore}"

echo "▶ 校验产物"
( cd "$HERE" && sha256sum -c SHA256SUMS )

echo "▶ 拉源码（main 分支）"
git clone "$HERE" "$DEST" 2>/dev/null || git clone "$(git -C "$HERE" remote get-url origin)" "$DEST"
git -C "$DEST" checkout main

echo "▶ 结果"
git -C "$DEST" log --oneline -1
git -C "$DEST" rev-list --count HEAD
echo "✔ 源码在 $DEST，产物在本仓库 backup-artifacts 分支的 apk/"
