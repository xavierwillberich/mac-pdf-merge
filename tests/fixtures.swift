import Foundation
import CoreGraphics
import PDFKit

let args = CommandLine.arguments
let dir = URL(fileURLWithPath: args[2], isDirectory: true)
let names = ["账单10.PDF", "账单2.pdf", "账单1.pdf"]
if args[1] == "create" {
    for (i, name) in names.enumerated() {
        var rect = CGRect(x: 0, y: 0, width: 100 + i, height: 200)
        let out = CGContext(dir.appendingPathComponent(name) as CFURL, mediaBox: &rect, nil)!
        for _ in 0..<(i + 1) {
            out.beginPDFPage(nil)
            out.setFillColor(red: 0.2, green: 0.35, blue: 0.65, alpha: 1)
            out.fill(rect.insetBy(dx: 10, dy: 10))
            out.endPDFPage()
        }
        out.closePDF()
    }
} else {
    let doc = PDFDocument(url: dir.appendingPathComponent("PDFMerge-Combined.pdf"))!
    let widths = (0..<doc.pageCount).map { Int(doc.page(at: $0)!.bounds(for: .mediaBox).width) }
    precondition(widths == [102, 102, 102, 101, 101, 100], "Page count or natural sort failed: \(widths)")
}
