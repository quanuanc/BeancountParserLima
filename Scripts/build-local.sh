#!/bin/bash
set -euo pipefail

# Build for local development (macOS only) and generate Swift bindings
# This is faster than building the full XCFramework

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
RUST_DIR="$PROJECT_ROOT/RustSource"
SWIFT_OUTPUT_DIR="$PROJECT_ROOT/Sources/BeancountParserLimaFFI"
UNIFFI_BINDGEN_REPO="https://github.com/mozilla/uniffi-rs"
UNIFFI_BINDGEN_TAG="v0.28.2"
CARGO_BIN_DIR="${CARGO_HOME:-$HOME/.cargo}/bin"
UNIFFI_BINDGEN_BIN="$CARGO_BIN_DIR/uniffi-bindgen"
export MACOSX_DEPLOYMENT_TARGET="12.0"

cd "$RUST_DIR"

rm -rf "$SWIFT_OUTPUT_DIR"/*

echo "Building Rust library for macOS..."
cargo build --release

echo "Generating Swift bindings..."
if [ ! -x "$UNIFFI_BINDGEN_BIN" ]; then
    echo "Installing uniffi-bindgen..."
    cargo install --git "$UNIFFI_BINDGEN_REPO" --tag "$UNIFFI_BINDGEN_TAG" \
        uniffi-bindgen-cli --bin uniffi-bindgen
fi

"$UNIFFI_BINDGEN_BIN" generate \
    --library "target/release/libbeancount_parser_lima_ffi.dylib" \
    --language swift \
    --out-dir "$SWIFT_OUTPUT_DIR"

echo "Swift bindings generated at: $SWIFT_OUTPUT_DIR"
ls -la "$SWIFT_OUTPUT_DIR"

echo ""
echo "Done! To test:"
echo "  cd $RUST_DIR && cargo test"
