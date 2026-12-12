#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
source_binary=bin/pdfmerge
if [[ ! -x "$source_binary" ]]; then
  bash scripts/build.sh
  source_binary=.build/pdfmerge
fi
services="$HOME/Library/Services"
target="$services/PDFMerge for Mac.workflow"
mkdir -p "$services"
if [[ -e "$target" || -L "$target" ]]; then
  printf '%s\n' 'Already installed. Run Uninstall first to replace it.' >&2
  exit 1
fi
stage=$(mktemp -d "$services/.pdfmerge-install.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
bundle="$stage/PDFMerge for Mac.workflow"
mkdir -p "$bundle/Contents/Resources"
cp workflow/Info.plist workflow/document.wflow "$bundle/Contents/"
cp -R workflow/Resources/. "$bundle/Contents/Resources/"
install -m 755 "$source_binary" "$bundle/Contents/Resources/pdfmerge"
mv -n "$bundle" "$target"
[[ ! -e "$bundle" ]]
if [[ -x /System/Library/CoreServices/pbs ]]; then /System/Library/CoreServices/pbs -flush || true; fi
printf '%s\n' 'Installed. Right-click a folder in Finder and look under Quick Actions or Services.'
