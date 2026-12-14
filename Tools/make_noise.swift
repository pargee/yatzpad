// Renders a small tileable monochrome noise texture used as a subtle grain
// overlay on the app background. Run: swift Tools/make_noise.swift <out.png>
import AppKit

let n = 220
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "noise.png"

var data = [UInt8](repeating: 0, count: n * n * 4)
for i in 0..<(n * n) {
    let v = UInt8(arc4random_uniform(256))
    data[i * 4 + 0] = v
    data[i * 4 + 1] = v
    data[i * 4 + 2] = v
    data[i * 4 + 3] = 255
}
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: &data, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n * 4,
                    space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let img = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: img)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
