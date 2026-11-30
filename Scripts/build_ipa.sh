#!/usr/bin/env bash
set -euo pipefail

APP_NAME="MthongiosvnIPA"
SCHEME="MthongiosvnIPA"
BUILD_DIR="./build"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
PAYLOAD_DIR="$BUILD_DIR/Payload"
IPA_OUTPUT="$BUILD_DIR/MthongiosvnIPA.ipa"

echo "=== [1/4] Kiểm tra và tạo Xcode Project từ project.yml ==="
if command -v xcodegen >/dev/null 2>&1; then
    xcodegen generate
else
    echo "Cảnh báo: Chưa cài xcodegen (brew install xcodegen). Đảm bảo file MthongiosvnIPA.xcodeproj đã tồn tại."
fi

rm -rf "$BUILD_DIR"
mkdir -p "$PAYLOAD_DIR"

echo "=== [2/4] Biên dịch ứng dụng Native iOS (Release - ARM64) ==="
xcodebuild clean archive \
    -project "$APP_NAME.xcodeproj" \
    -scheme "$SCHEME" \
    -configuration Release \
    -sdk iphoneos \
    -archivePath "$ARCHIVE_PATH" \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO \
    AD_HOC_CODE_SIGNING_ALLOWED=YES

echo "=== [3/4] Đóng gói cấu trúc Payload -> .ipa ==="
APP_BUNDLE=$(find "$ARCHIVE_PATH/Products/Applications" -name "*.app" | head -n 1)
if [ -z "$APP_BUNDLE" ]; then
    echo "Lỗi: Không tìm thấy file .app sau khi biên dịch!"
    exit 1
fi

cp -R "$APP_BUNDLE" "$PAYLOAD_DIR/"
cd "$BUILD_DIR"
zip -qry "MthongiosvnIPA.ipa" Payload
cd - >/dev/null

echo "=== [4/4] Hoàn tất! File IPA đã sẵn sàng tại: $IPA_OUTPUT ==="
