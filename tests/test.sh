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
output_name() {
    local dir="$1"
    local name="${dir##*/}"
    if [[ -f "$dir/$name-Merged.pdf" ]]; then
        [[ ! -e "$dir/$name-合并.pdf" ]] || return 1
        printf '%s\n' "$name-Merged.pdf"
    else
        [[ -f "$dir/$name-合并.pdf" ]] || return 1
        printf '%s\n' "$name-合并.pdf"
    fi
}
fixture() { /usr/bin/swift -module-cache-path "$root/.build/swift-cache" tests/fixtures.swift "$@"; }
fixture create "$dir"
cp "$dir/账单1.pdf" "$dir/PDFMerge-Combined.pdf"
ln -s '账单1.pdf' "$dir/link.pdf"
"$bin" "$dir"
output=$(output_name "$dir")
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
race_output=$(output_name "$tmp/race")
fixture verify "$tmp/race" "$race_output"
HOME="$tmp/home" ./install.command
installed="$tmp/home/Library/Services/PDFMerge for Mac.workflow/Contents"
plutil -lint "$installed/Info.plist" "$installed/document.wflow"
[[ -x "$installed/Resources/pdfmerge" ]]
[[ "$(plutil -extract NSServices.0.NSMenuItem.default raw "$installed/Info.plist")" == "Merge PDFs in Folder" ]]
menu_strings="$installed/Resources/zh-Hans.lproj/ServicesMenu.strings"
plutil -lint "$menu_strings"
[[ "$(plutil -extract 'Merge PDFs in Folder' raw "$menu_strings")" == "合并文件夹中的 PDF" ]]
mkdir "$tmp/installed"
fixture create "$tmp/installed"
"$installed/Resources/pdfmerge" "$tmp/installed"
installed_output=$(output_name "$tmp/installed")
[[ "${installed_output#installed}" == "${race_output#race}" ]]
fixture verify "$tmp/installed" "$installed_output"
if HOME="$tmp/home" ./install.command; then exit 1; fi
HOME="$tmp/home" ./uninstall.command
[[ ! -e "$installed" && -f "$tmp/race/$race_output" ]]
HOME="$tmp/home" ./uninstall.command
printf '%s\n' 'All integration tests passed.'
