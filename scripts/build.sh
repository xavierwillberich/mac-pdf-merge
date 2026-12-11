#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p .build
export CLANG_MODULE_CACHE_PATH="$PWD/.build/clang-cache"
for arch in arm64 x86_64; do
  /usr/bin/xcrun swiftc -module-cache-path "$PWD/.build/swift-cache" -O -target "${arch}-apple-macos13.0" -framework PDFKit Sources/main.swift -o ".build/pdfmerge-$arch"
done
/usr/bin/lipo -create .build/pdfmerge-arm64 .build/pdfmerge-x86_64 -output .build/pdfmerge
/usr/bin/codesign --force --sign - .build/pdfmerge
