import AppKit
import WebKit

// Legacy helper for macOS older than 11 (no WKWebView print support).
// usage: html2pdf_legacy <input.html> <output.pdf>
let args = CommandLine.arguments
guard args.count == 3 else { FileHandle.standardError.write("usage: html2pdf_legacy in.html out.pdf\n".data(using: .utf8)!); exit(2) }
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2])

final class Runner: NSObject, WebFrameLoadDelegate {
    let web: WebView
    let window: NSWindow
    var printing = false

    override init() {
        web = WebView(frame: NSRect(x: 0, y: 0, width: 800, height: 1000), frameName: nil, groupName: nil)
        window = NSWindow(contentRect: web.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = web
        super.init()
        web.frameLoadDelegate = self
    }

    func start() {
        web.mainFrame.load(URLRequest(url: input))
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) { exit(3) }
    }

    @objc func webView(_ sender: WebView!, didFinishLoadFor frame: WebFrame!) {
        guard frame == sender.mainFrame, !printing else { return }
        printing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.printToPDF() }
    }

    @objc func webView(_ sender: WebView!, didFailLoadWithError error: Error!, for frame: WebFrame!) { FileHandle.standardError.write("load failed: \(String(describing: error))\n".data(using: .utf8)!); exit(4) }
    @objc func webView(_ sender: WebView!, didFailProvisionalLoadWithError error: Error!, for frame: WebFrame!) { FileHandle.standardError.write("provisional load failed: \(String(describing: error))\n".data(using: .utf8)!); exit(4) }

    func printToPDF() {
        let info = NSPrintInfo()
        info.paperSize = NSSize(width: 595, height: 842) // A4
        info.topMargin = 28; info.bottomMargin = 28; info.leftMargin = 28; info.rightMargin = 28
        info.horizontalPagination = .fit
        info.verticalPagination = .automatic
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = output
        guard let op = web.mainFrame.frameView.printOperation(with: info) else { exit(6) }
        op.showsPrintPanel = false
        op.showsProgressPanel = false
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
