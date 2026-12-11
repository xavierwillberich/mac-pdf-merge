#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
[[ -x .build/pdfmerge ]]
mkdir -p dist
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
name=PDFMerge-for-Mac
mkdir -p "$stage/$name/bin"
cp -R workflow docs "$stage/$name/"
cp install.command uninstall.command README.md README.zh-CN.md CHANGELOG.md LICENSE "$stage/$name/"
cp .build/pdfmerge "$stage/$name/bin/"
archive="$PWD/dist/PDFMerge-for-Mac-v1.0.0.zip"
rm -f "$archive"
(cd "$stage" && COPYFILE_DISABLE=1 /usr/bin/zip -qrX "$archive" "$name")
(cd dist && shasum -a 256 PDFMerge-for-Mac-v1.0.0.zip > PDFMerge-for-Mac-v1.0.0.zip.sha256)
