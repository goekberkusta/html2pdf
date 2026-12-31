import AppKit
import WebKit

// usage: html2pdf <input.html> <output.pdf>
let args = CommandLine.arguments
guard args.count == 3 else { FileHandle.standardError.write("usage: html2pdf in.html out.pdf\n".data(using: .utf8)!); exit(2) }
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2])

final class Runner: NSObject, WKNavigationDelegate {
    let web: WKWebView
    let window: NSWindow
    var done = false

    override init() {
        // US Letter width at 72dpi; page size is set by the print info below
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 800, height: 1000))
        window = NSWindow(contentRect: web.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = web
        super.init()
        web.navigationDelegate = self
    }

    func start() {
        web.loadFileURL(input, allowingReadAccessTo: URL(fileURLWithPath: "/"))
        // safety net
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) { exit(3) }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // give images/fonts/scripts a moment to settle
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.printToPDF() }
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { exit(4) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { exit(4) }

    func printToPDF() {
        let info = NSPrintInfo()
        info.paperSize = NSSize(width: 595, height: 842) // A4
        info.topMargin = 28; info.bottomMargin = 28; info.leftMargin = 28; info.rightMargin = 28
        info.isHorizontallyCentered = false
        info.horizontalPagination = .fit
        info.verticalPagination = .automatic
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = output
        let op = web.printOperation(with: info)
        op.showsPrintPanel = false
        op.showsProgressPanel = false
        op.view?.frame = NSRect(x: 0, y: 0, width: 539, height: 786)
        op.runModal(for: window, delegate: self, didRun: #selector(printDone(_:success:contextInfo:)), contextInfo: nil)
    }

    @objc func printDone(_ op: NSPrintOperation, success: Bool, contextInfo: UnsafeMutableRawPointer?) {
        exit(success ? 0 : 5)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let runner = Runner()
runner.start()
app.run()
