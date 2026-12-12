import Foundation
import PDFKit
import Darwin

let legacyOutputName = "PDFMerge-Combined.pdf"
let preferredLanguages = UserDefaults.standard.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages
let useChinese = Bundle.preferredLocalizations(
    from: ["en", "zh-Hans"], forPreferences: preferredLanguages
).first == "zh-Hans"

func localized(_ english: String, _ chinese: String) -> String {
    useChinese ? chinese : english
}
struct Failure: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}
let fm = FileManager.default

func merge(_ path: String) throws -> (outputName: String, pages: Int) {
    let folder = URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL
    let folderName = folder.lastPathComponent
    let baseName = folderName == "/" ? "PDF" : folderName
    let englishOutput = "\(baseName)-Merged.pdf"
    let chineseOutput = "\(baseName)-合并.pdf"
    let outputName = localized(englishOutput, chineseOutput)
    let excludedNames = Set([englishOutput, chineseOutput, legacyOutputName].map { $0.lowercased() })
    let output = folder.appendingPathComponent(outputName)
    let keys: Set<URLResourceKey> = [.isRegularFileKey, .isSymbolicLinkKey]
    let inputs = try fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: Array(keys), options: .skipsHiddenFiles)
        .filter { url in
            guard url.pathExtension.lowercased() == "pdf", !excludedNames.contains(url.lastPathComponent.lowercased()) else { return false }
            let values = try url.resourceValues(forKeys: keys)
            return values.isRegularFile == true && values.isSymbolicLink != true
        }
        .sorted {
            let a = $0.lastPathComponent, b = $1.lastPathComponent
            let order = a.compare(b, options: [.numeric, .caseInsensitive], range: nil, locale: Locale(identifier: "en_US_POSIX"))
            return order == .orderedSame ? a.utf8.lexicographicallyPrecedes(b.utf8) : order == .orderedAscending
        }
    guard !fm.fileExists(atPath: output.path) else {
        throw Failure(localized("Output already exists. Move or rename it before merging again.", "合并结果已存在，请先移走或重命名。"))
    }
    guard inputs.count >= 2 else { throw Failure(localized("Select a folder containing at least two PDFs.", "文件夹至少需要两份 PDF。")) }
    let result = PDFDocument()
    var documents: [PDFDocument] = []
    for url in inputs {
        guard let doc = PDFDocument(url: url), !doc.isEncrypted, doc.pageCount > 0 else {
            throw Failure(localized("Unreadable, empty, or encrypted PDF", "无法读取、空白或加密的 PDF") + ": \(url.lastPathComponent)")
        }
        documents.append(doc)
        for index in 0..<doc.pageCount {
            guard let page = doc.page(at: index), let copied = page.copy() as? PDFPage else {
                throw Failure(localized("Unable to copy page", "无法复制页面") + ": \(url.lastPathComponent) #\(index + 1)")
            }
            result.insert(copied, at: result.pageCount)
        }
    }
    let pageCount = result.pageCount
    let tempDir = folder.appendingPathComponent(".pdfmerge-\(UUID().uuidString)", isDirectory: true)
    try fm.createDirectory(at: tempDir, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    defer { try? fm.removeItem(at: tempDir) }
    let temp = tempDir.appendingPathComponent("output.pdf")
    let written = withExtendedLifetime(documents) { result.write(to: temp) }
    guard written, PDFDocument(url: temp)?.pageCount == pageCount else {
        throw Failure(localized("Could not write and verify the merged PDF.", "无法写入并验证合并结果。"))
    }
    // A hard link publishes the complete file atomically and never overwrites an existing destination.
    let status = temp.withUnsafeFileSystemRepresentation { source in
        output.withUnsafeFileSystemRepresentation { destination in Darwin.link(source!, destination!) }
    }
    if status != 0 {
        let code = errno
        if code == EEXIST { throw Failure(localized("Output already exists.", "合并结果已存在。")) }
        throw Failure(localized("Cannot save the merged PDF", "无法保存合并结果") + ": \(String(cString: strerror(code)))")
    }
    return (outputName, pageCount)
}

func notice(_ message: String, error: Bool = false) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
    let command = error
        ? "display alert \"PDFMerge for Mac\" message (item 1 of argv) as warning"
        : "display notification (item 1 of argv) with title \"PDFMerge for Mac\""
    p.arguments = ["-e", "on run argv", "-e", command, "-e", "end run", "--", message]
    do { try p.run(); p.waitUntilExit() } catch { }
}

var args = Array(CommandLine.arguments.dropFirst())
let finder = args.first == "--finder"
if finder { args.removeFirst() }
guard !args.isEmpty else {
    fputs("Usage: pdfmerge [--finder] FOLDER...\n", stderr)
    exit(64)
}
var failed = false
var outputs: [String] = []
var errors: [String] = []
for path in args {
    do {
        let result = try merge(path)
        outputs.append(result.outputName)
        print(localized("\(result.outputName) (\(result.pages) pages)", "\(result.outputName)（\(result.pages) 页）"))
    } catch {
        failed = true
        let message = "\(URL(fileURLWithPath: path).lastPathComponent): \(error.localizedDescription)"
        errors.append(message)
        fputs(message + "\n", stderr)
    }
}
if finder {
    if outputs.count == 1 {
        notice(localized("Saved \(outputs[0]).", "已保存 \(outputs[0])。"))
    } else if !outputs.isEmpty {
        notice(localized("Saved merged PDFs in \(outputs.count) folders.", "已在 \(outputs.count) 个文件夹中分别保存合并结果。"))
    }
    if failed { notice(errors.joined(separator: "\n"), error: true) }
}
exit(failed ? 1 : 0)
