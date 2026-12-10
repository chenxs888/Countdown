#!/bin/bash
# 在 Mac 上一键构建 unsigned IPA，供 TrollStore 永久签名安装。
set -e
cd "$(dirname "$0")"

echo "==> 构建 unsigned Release (arm64)"
xcodebuild -project Countdown.xcodeproj -scheme Countdown \
  -configuration Release -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  build

APP="build/Build/Products/Release-iphoneos/Countdown.app"
if [ ! -d "$APP" ]; then
  echo "构建失败：找不到 $APP"
  exit 1
fi

echo "==> 打包 IPA"
rm -rf Payload Countdown-TrollStore.ipa
mkdir -p Payload
cp -r "$APP" Payload/
zip -qry Countdown-TrollStore.ipa Payload
rm -rf Payload

echo ""
echo "==> 完成：$(pwd)/Countdown-TrollStore.ipa"
echo "把它传到 iPhone，用 TrollStore 打开安装即可（永久签名，无需续签）。"
