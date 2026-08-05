import Cocoa

func createIconImage(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
        // Draw macOS Squircle Card Background
        let margin = size * 0.1
        let cardRect = NSRect(x: margin, y: margin, width: size - 2 * margin, height: size - 2 * margin)
        let cornerRadius = size * 0.22
        let path = NSBezierPath(roundedRect: cardRect, xRadius: cornerRadius, yRadius: cornerRadius)
        
        // Dark Obsidian / Slate Glass Gradient
        let gradient = NSGradient(starting: NSColor(calibratedRed: 0.15, green: 0.15, blue: 0.18, alpha: 1.0),
                                  ending: NSColor(calibratedRed: 0.08, green: 0.08, blue: 0.10, alpha: 1.0))
        gradient?.draw(in: path, angle: -45)
        
        // Subtle Specular Border Stroke
        NSColor(calibratedWhite: 1.0, alpha: 0.2).setStroke()
        path.lineWidth = size * 0.015
        path.stroke()
        
        // Draw Vibrant Tomato Body in Center
        let center = size / 2.0
        let tomatoRadius = size * 0.26
        let tomatoRect = NSRect(x: center - tomatoRadius, y: center - tomatoRadius - size * 0.02, width: tomatoRadius * 2, height: tomatoRadius * 2)
        let tomatoPath = NSBezierPath(ovalIn: tomatoRect)
        
        NSColor(calibratedRed: 0.95, green: 0.26, blue: 0.22, alpha: 1.0).setFill()
        tomatoPath.fill()
        
        // Stem & Leaves
        let stemPath = NSBezierPath()
        stemPath.move(to: NSPoint(x: center, y: center + tomatoRadius - size * 0.02))
        stemPath.line(to: NSPoint(x: center, y: center + tomatoRadius + size * 0.06))
        NSColor(calibratedRed: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
        stemPath.lineWidth = size * 0.025
        stemPath.lineCapStyle = .round
        stemPath.stroke()
        
        let leaf1 = NSBezierPath()
        leaf1.move(to: NSPoint(x: center, y: center + tomatoRadius + size * 0.01))
        leaf1.curve(to: NSPoint(x: center - size * 0.1, y: center + tomatoRadius + size * 0.04),
                    controlPoint1: NSPoint(x: center - size * 0.05, y: center + tomatoRadius + size * 0.05),
                    controlPoint2: NSPoint(x: center - size * 0.08, y: center + tomatoRadius + size * 0.05))
        NSColor(calibratedRed: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
        leaf1.lineWidth = size * 0.02
        leaf1.lineCapStyle = .round
        leaf1.stroke()

        let leaf2 = NSBezierPath()
        leaf2.move(to: NSPoint(x: center, y: center + tomatoRadius + size * 0.01))
        leaf2.curve(to: NSPoint(x: center + size * 0.1, y: center + tomatoRadius + size * 0.04),
                    controlPoint1: NSPoint(x: center + size * 0.05, y: center + tomatoRadius + size * 0.05),
                    controlPoint2: NSPoint(x: center + size * 0.08, y: center + tomatoRadius + size * 0.05))
        NSColor(calibratedRed: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
        leaf2.lineWidth = size * 0.02
        leaf2.lineCapStyle = .round
        leaf2.stroke()

        return true
    }
    return image
}

func savePNG(image: NSImage, path: String) {
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else { return }
    try? pngData.write(to: URL(fileURLWithPath: path))
}

let fileManager = FileManager.default
let iconsetDir = "AppIcon.iconset"
try? fileManager.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true, attributes: nil)

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, size) in sizes {
    let img = createIconImage(size: size)
    savePNG(image: img, path: "\(iconsetDir)/\(filename)")
}
print("Generated iconset successfully.")
