import AppKit
let s: CGFloat = 1024
let img = NSImage(size: NSSize(width: s, height: s))
img.lockFocus()
let bg = NSBezierPath(roundedRect: NSRect(x: 40, y: 40, width: 944, height: 944), xRadius: 210, yRadius: 210)
NSGradient(starting: NSColor(red: 0.95, green: 0.30, blue: 0.27, alpha: 1), ending: NSColor(red: 0.75, green: 0.12, blue: 0.20, alpha: 1))!.draw(in: bg, angle: -90)
// paper
let paper = NSBezierPath(roundedRect: NSRect(x: 290, y: 190, width: 444, height: 600), xRadius: 36, yRadius: 36)
NSColor.white.setFill(); paper.fill()
NSColor(white: 0.8, alpha: 1).setFill()
for (i, w) in [330, 330, 250, 330, 200].enumerated() {
  NSBezierPath(roundedRect: NSRect(x: 340, y: 700 - CGFloat(i) * 70, width: CGFloat(w), height: 26), xRadius: 13, yRadius: 13).fill()
}
// PDF badge
let badge = NSBezierPath(roundedRect: NSRect(x: 240, y: 230, width: 330, height: 150), xRadius: 30, yRadius: 30)
NSColor(red: 0.12, green: 0.12, blue: 0.14, alpha: 1).setFill(); badge.fill()
let p = NSMutableParagraphStyle(); p.alignment = .center
("PDF" as NSString).draw(in: NSRect(x: 240, y: 252, width: 330, height: 110), withAttributes: [.font: NSFont.systemFont(ofSize: 110, weight: .heavy), .foregroundColor: NSColor.white, .paragraphStyle: p])
img.unlockFocus()
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "icon.png"))
