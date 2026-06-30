#!/bin/bash
set -e

clean_project() {
    rm -rf build HWInfo.ipa
    echo "Project cleaned."
}

build_project() {
    export DEVELOPER_DIR="/Volumes/EX/Applications/Xcode.app/Contents/Developer"
    TARGET_TRIPLE="arm64-apple-ios16.0"
    APP_NAME="HWInfo"
    BUILD_DIR="build"
    APP_BUNDLE_DIR="$BUILD_DIR/$APP_NAME.app"

    echo "=== Staging environment ==="
    rm -rf "$BUILD_DIR"
    mkdir -p "$APP_BUNDLE_DIR"

    echo "=== Locating iOS SDK ==="
    SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)
    echo "SDK Path: $SDK_PATH"

    echo "=== Listing Source Files ==="
    SOURCES=(
        "Source/App.swift"
        "Source/Theme.swift"
        "Source/SystemInfoHelper.swift"
        "Source/Views/DashboardView.swift"
        "Source/Views/CPUView.swift"
        "Source/Views/MemoryView.swift"
        "Source/Views/StorageView.swift"
        "Source/Views/NetworkView.swift"
        "Source/Views/BatteryView.swift"
        "Source/Views/SensorsView.swift"
    )

    echo "=== Compiling iOS Executable ==="
    xcrun --sdk iphoneos swiftc \
        -target "$TARGET_TRIPLE" \
        -sdk "$SDK_PATH" \
        -parse-as-library \
        -O \
        -o "$APP_BUNDLE_DIR/$APP_NAME" \
        "${SOURCES[@]}"

    echo "=== Copying metadata and assets ==="
    cp Resources/Info.plist "$APP_BUNDLE_DIR/Info.plist"
    plutil -convert binary1 "$APP_BUNDLE_DIR/Info.plist"
    cp Resources/AppIcon*.png "$APP_BUNDLE_DIR/"
    echo -n "APPL????" > "$APP_BUNDLE_DIR/PkgInfo"

    echo "=== Creating IPA package ==="
    mkdir -p "$BUILD_DIR/Payload"
    cp -r "$APP_BUNDLE_DIR" "$BUILD_DIR/Payload/"
    cd "$BUILD_DIR"
    zip -q -r "../$APP_NAME.ipa" Payload
    cd ..

    echo "=== Cleaning up ==="
    rm -rf "$BUILD_DIR/Payload"

    echo "=== SUCCESS! Build completed ==="
    echo "Artifact generated: $APP_NAME.ipa"
    file "$APP_NAME.ipa"
    ls -la "$APP_NAME.ipa"
}

case "$1" in
    clean)
        clean_project
        ;;
    build|*)
        build_project
        ;;
esac
