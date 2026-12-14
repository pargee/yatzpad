// Renders the 1024×1024 YatzPad app icon: two glowing dice on a deep midnight
// gradient. Run: swift Tools/make_icon.swift <output.png>
import AppKit

let size = 1024.0
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"

guard let ctx = CGContext(data: nil, width: Int(size), height: Int(size),
                          bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("no context")
}
let cs = CGColorSpaceCreateDeviceRGB()
func rgb(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [r, g, b, a])!
}

let accent = rgb(0.29, 0.55, 0.98)          // YatzPad blue
let accentBright = rgb(0.42, 0.66, 1.0)

// Midnight gradient background (Xcode masks the corners).
let bg = CGGradient(colorsSpace: cs,
                    colors: [rgb(0.11, 0.14, 0.22), rgb(0.03, 0.04, 0.07)] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: size),
                       end: CGPoint(x: size, y: 0), options: [])

// Soft accent glow behind the dice.
let glow = CGGradient(colorsSpace: cs,
                      colors: [rgb(0.29, 0.55, 0.98, 0.55), rgb(0.29, 0.55, 0.98, 0)] as CFArray,
                      locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: size * 0.5, y: size * 0.52), startRadius: 0,
                       endCenter: CGPoint(x: size * 0.5, y: size * 0.52), endRadius: size * 0.5, options: [])

// Pip layout on a 3×3 grid for a given face value.
func pips(_ face: Int) -> [(Int, Int)] {
    switch face {
    case 1: return [(1, 1)]
    case 2: return [(0, 0), (2, 2)]
    case 3: return [(0, 0), (1, 1), (2, 2)]
    case 4: return [(0, 0), (2, 0), (0, 2), (2, 2)]
    case 5: return [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)]
    default: return [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)]
    }
}

func drawDie(_ rect: CGRect, face: Int, pipColor: CGColor) {
    let corner = rect.width * 0.22
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -rect.width * 0.03), blur: rect.width * 0.10,
                  color: rgb(0, 0, 0, 0.45))
    let path = CGPath(roundedRect: rect, cornerWidth: corner, cornerHeight: corner, transform: nil)
    ctx.addPath(path)
    ctx.setFillColor(rgb(0.97, 0.98, 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    let inset = rect.width * 0.20
    let grid = rect.insetBy(dx: inset, dy: inset)
    let step = grid.width / 2
    let pipR = rect.width * 0.082
    ctx.setFillColor(pipColor)
    for (col, row) in pips(face) {
        let x = grid.minX + CGFloat(col) * step
        let y = grid.minY + CGFloat(row) * step
        ctx.fillEllipse(in: CGRect(x: x - pipR, y: y - pipR, width: pipR * 2, height: pipR * 2))
    }
}

// Big die (5) up-left, smaller die (2) down-right, slightly overlapping.
let big = CGRect(x: size * 0.16, y: size * 0.30, width: size * 0.50, height: size * 0.50)
let small = CGRect(x: size * 0.52, y: size * 0.14, width: size * 0.34, height: size * 0.34)
drawDie(big, face: 5, pipColor: accent)
drawDie(small, face: 2, pipColor: accentBright)

guard let img = ctx.makeImage() else { fatalError("no image") }
let rep = NSBitmapImageRep(cgImage: img)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
