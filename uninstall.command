#!/bin/bash
set -euo pipefail
target="$HOME/Library/Services/PDFMerge for Mac.workflow"
if [[ ! -e "$target" && ! -L "$target" ]]; then
  printf '%s\n' 'Not installed.'
  exit 0
fi
[[ ! -L "$target" && -f "$target/Contents/Info.plist" ]]
id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$target/Contents/Info.plist")
[[ "$id" == org.pdfmerge.mac.finder ]] || { printf '%s\n' 'Unexpected workflow at install path; not removed.' >&2; exit 1; }
rm -r -- "$target"
if [[ -x /System/Library/CoreServices/pbs ]]; then /System/Library/CoreServices/pbs -flush || true; fi
printf '%s\n' 'Uninstalled. No PDFs were removed.'
