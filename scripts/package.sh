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
version=$(plutil -extract CFBundleVersion raw workflow/Info.plist)
archive="$name-v$version.zip"
(cd "$stage" && COPYFILE_DISABLE=1 /usr/bin/zip -qrX "$archive" "$name")
(cd "$stage" && shasum -a 256 "$archive" > "$archive.sha256")
mv -f "$stage/$archive" "$stage/$archive.sha256" dist/
