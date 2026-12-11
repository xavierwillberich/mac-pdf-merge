#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
tag=v1.0.0
account=$(gh api user --jq .login)
repo="$account/mac-pdf-merge"
[[ "$(git rev-parse HEAD)" == "$(git rev-list -n 1 "$tag")" ]]
[[ -z "$(git status --porcelain)" ]]
(cd dist && shasum -a 256 -c PDFMerge-for-Mac-v1.0.0.zip.sha256)
gh repo create "$repo" --public --source . --remote origin --push --description "Merge PDFs from Finder with macOS PDFKit."
git push origin "refs/tags/$tag"
gh release create "$tag" --repo "$repo" --verify-tag --title 'PDFMerge for Mac v1.0.0' --notes-file CHANGELOG.md \
  "dist/PDFMerge-for-Mac-v1.0.0.zip" "dist/PDFMerge-for-Mac-v1.0.0.zip.sha256"
gh repo view "$repo" --json url,visibility
gh release view "$tag" --repo "$repo" --json url,assets
