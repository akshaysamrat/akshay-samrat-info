// Prints an HTML file to an A4 PDF with the system WebKit (no browser install needed).
// Usage: swift html2pdf.swift <input.html> <output.pdf>
import Cocoa
import WebKit

let args = CommandLine.arguments
guard args.count == 3 else { print("usage: html2pdf <in.html> <out.pdf>"); exit(2) }
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2])
let mm = 72.0 / 25.4

final class Printer: NSObject, WKNavigationDelegate {
    let window: NSWindow
    let web: WKWebView
    init(window: NSWindow, web: WKWebView) { self.window = window; self.web = web }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.printNow() }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("load failed: \(error)"); exit(1)
    }

    func printNow() {
        let info = NSPrintInfo()
        info.paperSize = NSSize(width: 210 * mm, height: 297 * mm)
        info.topMargin = 12 * mm
        info.bottomMargin = 12 * mm
        info.leftMargin = 14 * mm
        info.rightMargin = 14 * mm
        info.horizontalPagination = .fit
        info.verticalPagination = .automatic
        info.isHorizontallyCentered = false
        info.isVerticallyCentered = false
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = output
        let op = web.printOperation(with: info)
        op.showsPrintPanel = false
        op.showsProgressPanel = false
        op.view?.frame = web.bounds
        op.runModal(for: window, delegate: self, didRun: #selector(done(_:success:contextInfo:)), contextInfo: nil)
    }

    @objc func done(_ op: NSPrintOperation, success: Bool, contextInfo: UnsafeMutableRawPointer?) {
        print(success ? "saved \(output.path)" : "print failed")
        exit(success ? 0 : 1)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let frame = NSRect(x: -10000, y: -10000, width: 182 * mm * 96 / 72, height: 1100)
let window = NSWindow(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
let web = WKWebView(frame: NSRect(origin: .zero, size: frame.size))
window.contentView = web
window.orderBack(nil)
let printer = Printer(window: window, web: web)
web.navigationDelegate = printer
web.loadFileURL(input, allowingReadAccessTo: input.deletingLastPathComponent())
DispatchQueue.main.asyncAfter(deadline: .now() + 60) { print("timeout"); exit(1) }
app.run()
