# PDFMerge for Mac

[简体中文](README.zh-CN.md)

**Right-click a folder in Finder to merge its PDFs in filename order.** Drop your monthly bills into one folder, then merge the whole batch without selecting each file. Natural sorting keeps `Bill 2.pdf` before `Bill 10.pdf`. Everything runs locally with Apple's PDFKit.

[![Download latest release](https://img.shields.io/badge/Download%20latest-macOS-blue?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/xavierwillberich/mac-pdf-merge/releases/latest)

[Download page (ZIP installer and SHA256 checksum)](https://github.com/xavierwillberich/mac-pdf-merge/releases/latest) · macOS 13+ · Intel / Apple silicon

The v1.0.0 download uses the earlier menu label and output name.

## Install

1. Clone or download this repository. If upgrading, run `uninstall.command` first.
2. In the repository folder, run `./install.command` in Terminal. Source installation requires the Xcode Command Line Tools and runs without administrator privileges.
3. In Finder, right-click a **folder** and choose **Quick Actions → Merge PDFs in Folder**. On some systems the item is under **Services**, or must first be enabled in Finder's Quick Actions customization or Keyboard Shortcuts → Services.

Requires macOS 13 or later on Intel or Apple silicon. The ZIP includes an ad-hoc-signed binary and is not notarized. From source, installation requires Xcode Command Line Tools.

## Usage

The action merges at least two top-level PDFs. For example, `账单1.pdf`, `账单2.pdf` and `账单10.PDF` are appended in that order. Hidden files and symbolic links are ignored. The menu, messages, and output suffix follow the macOS preferred language (English or Simplified Chinese). The result is saved in the same folder as `<folder name>-Merged.pdf` in English or `<folder name>-合并.pdf` in Chinese. Both names and the earlier `PDFMerge-Combined.pdf` are excluded from the input. Originals are unchanged. Move or rename an existing output before merging again, and keep it outside the input folder if you don't want a renamed PDF included.

Unreadable, encrypted, or zero-page PDFs stop the merge for that folder without leaving a result. The Finder action reports success via macOS notifications and failure via an alert. Notifications can be suppressed by system settings. Merging copies pages into a new document, not document-level bookmarks or digital signatures. Interactive forms are not guaranteed to retain their behavior. The destination filesystem must support hard links for atomic no-overwrite publishing.

## Uninstall and develop

Double-click `uninstall.command` to remove only the workflow. Existing PDFs stay in place.

```sh
./scripts/build.sh
./tests/test.sh
./scripts/package.sh
```

MIT licensed.

[Illustrated installation and usage](docs/INSTALL.md)
