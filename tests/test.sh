#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
root=$PWD
bin="${1:-$root/.build/pdfmerge}"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export CLANG_MODULE_CACHE_PATH="$root/.build/clang-cache"
mkdir -p "$tmp/含空格 的账单" "$tmp/empty" "$tmp/home" "$tmp/race"
dir="$tmp/含空格 的账单"
output="含空格 的账单-合并.pdf"
fixture() { /usr/bin/swift -module-cache-path "$root/.build/swift-cache" tests/fixtures.swift "$@"; }
fixture create "$dir"
cp "$dir/账单1.pdf" "$dir/PDFMerge-Combined.pdf"
ln -s '账单1.pdf' "$dir/link.pdf"
"$bin" "$dir"
fixture verify "$dir" "$output"
before=$(shasum -a 256 "$dir/$output")
if "$bin" "$dir"; then exit 1; fi
[[ "$before" == "$(shasum -a 256 "$dir/$output")" ]]
rm "$dir/$output"
printf 'broken' > "$dir/bad.pdf"
if "$bin" "$dir"; then exit 1; fi
[[ ! -e "$dir/$output" ]]
if "$bin" "$tmp/empty"; then exit 1; fi
fixture create "$tmp/race"
"$bin" "$tmp/race" > "$tmp/first" 2>&1 & first=$!
"$bin" "$tmp/race" > "$tmp/second" 2>&1 & second=$!
wins=0
if wait "$first"; then wins=$((wins + 1)); fi
if wait "$second"; then wins=$((wins + 1)); fi
[[ $wins == 1 ]]
fixture verify "$tmp/race" "race-合并.pdf"
HOME="$tmp/home" ./install.command
installed="$tmp/home/Library/Services/PDFMerge for Mac.workflow/Contents"
plutil -lint "$installed/Info.plist" "$installed/document.wflow"
[[ -x "$installed/Resources/pdfmerge" ]]
[[ "$(plutil -extract NSServices.0.NSMenuItem.default raw "$installed/Info.plist")" == "合并文件夹中的 PDF" ]]
if HOME="$tmp/home" ./install.command; then exit 1; fi
HOME="$tmp/home" ./uninstall.command
[[ ! -e "$installed" && -f "$tmp/race/race-合并.pdf" ]]
HOME="$tmp/home" ./uninstall.command
printf '%s\n' 'All integration tests passed.'
