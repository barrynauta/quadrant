// Draws the app icon: four rounded squares, the first one filled. Usage: swift tools/make_icon.swift <out.icns>
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
let set = out.deletingPathExtension().appendingPathExtension("iconset")
try? FileManager.default.removeItem(at: set)
try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)

func draw(_ side: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(side), plate = NSRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    NSColor.white.setFill()
    NSBezierPath(roundedRect: plate, xRadius: s * 0.18, yRadius: s * 0.18).fill()
    let cell = s * 0.25, gap = s * 0.06, left = (s - 2 * cell - gap) / 2
    for (n, color) in [NSColor.systemBlue, .systemTeal, .systemGray, .lightGray].enumerated() {
        color.setFill()
        let x = left + CGFloat(n % 2) * (cell + gap), y = left + CGFloat(1 - n / 2) * (cell + gap)
        NSBezierPath(roundedRect: NSRect(x: x, y: y, width: cell, height: cell), xRadius: s * 0.05, yRadius: s * 0.05).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for side in [16, 32, 128, 256, 512] {
    try draw(side).write(to: set.appendingPathComponent("icon_\(side)x\(side).png"))
    try draw(side * 2).write(to: set.appendingPathComponent("icon_\(side)x\(side)@2x.png"))
}
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", set.path, "-o", out.path]
try p.run()
p.waitUntilExit()
try? FileManager.default.removeItem(at: set)
