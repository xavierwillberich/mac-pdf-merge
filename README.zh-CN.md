# PDFMerge for Mac

[English](README.md)

**在 Finder 右键一个文件夹，按文件名顺序合并里面的 PDF。** 把每月账单放进同一个文件夹，就能一次合并，不用逐份选中。自然排序会把 `账单2.pdf` 排在 `账单10.pdf` 前面。合并使用 macOS 自带的 PDFKit，全程在本机完成。

[![下载最新版](https://img.shields.io/badge/下载最新版-macOS-blue?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/xavierwillberich/mac-pdf-merge/releases/latest)

[下载页面（ZIP 安装包及 SHA256 校验文件）](https://github.com/xavierwillberich/mac-pdf-merge/releases/latest) · macOS 13+ · Intel / Apple silicon

v1.0.0 下载包使用旧菜单名和旧输出名。

## 安装

1. 克隆或下载本仓库。若已安装旧版，先运行 `uninstall.command`。
2. 在终端进入仓库目录，运行 `./install.command`。源码安装需要 Xcode 命令行工具，无需管理员权限。
3. 在 Finder 右键点击**文件夹**，选择「快速操作 → 合并文件夹中的 PDF」。某些版本会把它放在「服务」菜单下，也可能需要先在 Finder 的快速操作自定义菜单或「键盘快捷键 → 服务」里启用。

支持 macOS 13 或更新版本的 Intel 与 Apple 芯片 Mac。ZIP 内的二进制仅有临时签名，未经 Apple 公证。从源码安装需要 Xcode 命令行工具。

## 使用

至少准备两份 PDF，不扫描子文件夹、不跟随符号链接、不包含隐藏文件。支持中文文件名，按自然顺序合并，例如 `账单1.pdf`、`账单2.pdf`、`账单10.PDF`。菜单、提示和输出文件名后缀随 macOS 首选语言显示为简体中文或英文。结果保存在同目录，中文为「文件夹名-合并.pdf」，英文为「文件夹名-Merged.pdf」。两种结果文件以及旧版的 `PDFMerge-Combined.pdf` 都会从输入中排除，原件保留。已有结果不会被覆盖。重新合并前请将结果移出该目录，或者重命名（留在目录内的改名 PDF 会作为输入）。

遇到损坏、加密或零页 PDF 时，该文件夹不会生成结果。成功时发送系统通知，失败时显示提示。系统通知设置可能隐藏通知。合并以页面为单位，不保留文档级书签或数字签名，不保证交互表单保持原样。输出目录所在文件系统必须支持硬链接，以便安全写入并防止覆盖。

## 卸载与测试

双击 `uninstall.command` 仅移除快捷操作，不删除任何 PDF。

```sh
./scripts/build.sh
./tests/test.sh
./scripts/package.sh
```

采用 MIT 许可证。

[安装教程与结果示例](docs/INSTALL.md)
