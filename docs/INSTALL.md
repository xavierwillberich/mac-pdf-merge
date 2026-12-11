# Installation / 安装教程

1. Extract the release ZIP / 解压 Release ZIP。
2. Run `install.command` from the extracted folder / 运行解压目录中的 `install.command`。
3. Right-click a folder of PDFs in Finder / 在 Finder 右键点击包含 PDF 的文件夹。
4. Choose **Quick Actions → Merge PDFs with PDFMerge** (or **Services**) / 选择「快速操作 → Merge PDFs with PDFMerge」，也可检查「服务」子菜单。
5. Find `PDFMerge-Combined.pdf` inside the chosen folder / 在原目录中查看 `PDFMerge-Combined.pdf`。

To check a downloaded ZIP before running it / 运行前可核验 ZIP：

```sh
shasum -a 256 -c PDFMerge-for-Mac-v1.0.0.zip.sha256
```

Run `uninstall.command` to remove the workflow without touching any PDF files.
运行 `uninstall.command` 即可卸载，不会删除 PDF 文件。

## Sample output / 合并结果示例

This preview shows the first page rendered from a real six-page merge of synthetic test PDFs. It is not a Finder screenshot.
下图来自真实的六页测试合并结果，展示第一页，不是 Finder 界面截图。

![First page of the merged synthetic test output](sample-output.png)
