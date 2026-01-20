#!/bin/bash
set -euo pipefail

# Build XCFramework for BeancountParserLimaFFI
# Supports iOS (device + simulator) and macOS

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
RUST_DIR="$PROJECT_ROOT/RustSource"
OUTPUT_DIR="$PROJECT_ROOT/XCFrameworks"
SWIFT_OUTPUT_DIR="$PROJECT_ROOT/Sources/BeancountParserLimaFFI"

# Library name
LIB_NAME="libbeancount_parser_lima_ffi"
# Clang module name used by Swift bindings
FFI_MODULE_NAME="BeancountParserLimaFFI"
UNIFFI_BINDGEN_REPO="https://github.com/mozilla/uniffi-rs"
UNIFFI_BINDGEN_TAG="v0.28.2"
CARGO_BIN_DIR="${CARGO_HOME:-$HOME/.cargo}/bin"
UNIFFI_BINDGEN_BIN="$CARGO_BIN_DIR/uniffi-bindgen"
export MACOSX_DEPLOYMENT_TARGET="12.0"
export IPHONEOS_DEPLOYMENT_TARGET="15.0"

# Clean previous builds
rm -rf "$OUTPUT_DIR"/*.xcframework
mkdir -p "$OUTPUT_DIR"
mkdir -p "$SWIFT_OUTPUT_DIR"
rm -rf "$SWIFT_OUTPUT_DIR"/*

echo "Building Rust library..."
cd "$RUST_DIR"

# Check if required targets are installed
TARGETS=(
    "aarch64-apple-darwin"      # macOS ARM64
    "x86_64-apple-darwin"       # macOS x86_64
    "aarch64-apple-ios"         # iOS device
    "aarch64-apple-ios-sim"     # iOS simulator ARM64
    "x86_64-apple-ios"          # iOS simulator x86_64
)

for target in "${TARGETS[@]}"; do
    if ! rustup target list --installed | grep -q "$target"; then
        echo "Installing target: $target"
        rustup target add "$target"
    fi
done

# Build for all targets
echo "Building for macOS ARM64..."
cargo build --release --target aarch64-apple-darwin

echo "Building for macOS x86_64..."
cargo build --release --target x86_64-apple-darwin

echo "Building for iOS device..."
cargo build --release --target aarch64-apple-ios

echo "Building for iOS simulator ARM64..."
cargo build --release --target aarch64-apple-ios-sim

echo "Building for iOS simulator x86_64..."
cargo build --release --target x86_64-apple-ios

# Create fat libraries
echo "Creating fat libraries..."

# macOS universal
mkdir -p "$RUST_DIR/target/universal-macos/release"
lipo -create \
    "$RUST_DIR/target/aarch64-apple-darwin/release/$LIB_NAME.a" \
    "$RUST_DIR/target/x86_64-apple-darwin/release/$LIB_NAME.a" \
    -output "$RUST_DIR/target/universal-macos/release/$LIB_NAME.a"

# iOS Simulator universal
mkdir -p "$RUST_DIR/target/universal-ios-sim/release"
lipo -create \
    "$RUST_DIR/target/aarch64-apple-ios-sim/release/$LIB_NAME.a" \
    "$RUST_DIR/target/x86_64-apple-ios/release/$LIB_NAME.a" \
    -output "$RUST_DIR/target/universal-ios-sim/release/$LIB_NAME.a"

# Generate Swift bindings using uniffi-bindgen
echo "Generating Swift bindings..."
if [ ! -f "$RUST_DIR/target/aarch64-apple-darwin/release/$LIB_NAME.dylib" ]; then
    cargo build --release --target aarch64-apple-darwin
fi

if [ ! -x "$UNIFFI_BINDGEN_BIN" ]; then
    echo "Installing uniffi-bindgen..."
    cargo install --git "$UNIFFI_BINDGEN_REPO" --tag "$UNIFFI_BINDGEN_TAG" \
        uniffi-bindgen-cli --bin uniffi-bindgen
fi

"$UNIFFI_BINDGEN_BIN" generate \
    --library "$RUST_DIR/target/aarch64-apple-darwin/release/$LIB_NAME.dylib" \
    --language swift \
    --out-dir "$SWIFT_OUTPUT_DIR"
MODULEMAP_SOURCE="$SWIFT_OUTPUT_DIR/module.modulemap"
echo "Creating module map..."
cat > "$MODULEMAP_SOURCE" << EOF
framework module ${FFI_MODULE_NAME} {
    umbrella header "BeancountParserLimaFFI.h"
    export *
    module * { export * }
}
EOF

# Create XCFramework
echo "Creating XCFramework..."

# Prepare framework structure for each platform
prepare_framework() {
    local platform=$1
    local lib_path=$2
    local framework_dir="$RUST_DIR/target/$platform/BeancountParserLimaFFI.framework"

    rm -rf "$framework_dir"
    mkdir -p "$framework_dir/Headers"
    mkdir -p "$framework_dir/Modules"

    cp "$lib_path" "$framework_dir/BeancountParserLimaFFI"
    cp "$SWIFT_OUTPUT_DIR"/*.h "$framework_dir/Headers/" 2>/dev/null || true
    cp "$MODULEMAP_SOURCE" "$framework_dir/Modules/module.modulemap"

    # Create Info.plist
    cat > "$framework_dir/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>BeancountParserLimaFFI</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.BeancountParserLimaFFI</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>BeancountParserLimaFFI</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>MinimumOSVersion</key>
    <string>13.0</string>
</dict>
</plist>
PLIST

    echo "$framework_dir"
}

MACOS_FRAMEWORK=$(prepare_framework "universal-macos/release" "$RUST_DIR/target/universal-macos/release/$LIB_NAME.a")
IOS_DEVICE_FRAMEWORK=$(prepare_framework "aarch64-apple-ios/release" "$RUST_DIR/target/aarch64-apple-ios/release/$LIB_NAME.a")
IOS_SIM_FRAMEWORK=$(prepare_framework "universal-ios-sim/release" "$RUST_DIR/target/universal-ios-sim/release/$LIB_NAME.a")

xcodebuild -create-xcframework \
    -framework "$MACOS_FRAMEWORK" \
    -framework "$IOS_DEVICE_FRAMEWORK" \
    -framework "$IOS_SIM_FRAMEWORK" \
    -output "$OUTPUT_DIR/BeancountParserLimaFFI.xcframework"

echo "XCFramework created at: $OUTPUT_DIR/BeancountParserLimaFFI.xcframework"
echo "Swift bindings generated at: $SWIFT_OUTPUT_DIR"

# Cleanup intermediate frameworks
rm -rf "$RUST_DIR/target/universal-macos/release/BeancountParserLimaFFI.framework"
rm -rf "$RUST_DIR/target/aarch64-apple-ios/release/BeancountParserLimaFFI.framework"
rm -rf "$RUST_DIR/target/universal-ios-sim/release/BeancountParserLimaFFI.framework"

echo "Done!"
