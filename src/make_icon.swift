// 產生 App 圖示 PNG：swift make_icon.swift 輸出.png
import AppKit

let size: CGFloat = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()

let rect = NSRect(x: 80, y: 80, width: size - 160, height: size - 160)
let bg = NSBezierPath(roundedRect: rect, xRadius: 190, yRadius: 190)
NSGradient(starting: NSColor(red: 0.98, green: 0.36, blue: 0.40, alpha: 1),
           ending: NSColor(red: 0.62, green: 0.18, blue: 0.86, alpha: 1))!.draw(in: bg, angle: -60)

let note = NSAttributedString(string: "♫", attributes: [
    .font: NSFont.systemFont(ofSize: 440, weight: .bold),
    .foregroundColor: NSColor.white])
let ns = note.size()
note.draw(at: NSPoint(x: (size - ns.width) / 2, y: 370))

let label = NSAttributedString(string: "FLAC → ALAC", attributes: [
    .font: NSFont.systemFont(ofSize: 110, weight: .heavy),
    .foregroundColor: NSColor.white])
let ls = label.size()
label.draw(at: NSPoint(x: (size - ls.width) / 2, y: 190))

img.unlockFocus()
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
