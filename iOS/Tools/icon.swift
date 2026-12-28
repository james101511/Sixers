// 產生 app 圖示：深藍球場、中圈和「76」。用法：swift iOS/Tools/icon.swift 輸出.png
import AppKit
let n = 1024
let ctx = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
func c(_ h: UInt32, _ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: a) }
let g = CGGradient(colorsSpace: nil, colors: [c(0x24498a), c(0x0f2245)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(g, start: CGPoint(x: 900, y: 1024), end: CGPoint(x: 200, y: 0), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
ctx.setStrokeColor(c(0xffffff, 0.22)); ctx.setLineWidth(14)
ctx.move(to: CGPoint(x: 0, y: 512)); ctx.addLine(to: CGPoint(x: 1024, y: 512)); ctx.strokePath()
ctx.strokeEllipse(in: CGRect(x: 82, y: 82, width: 860, height: 860))
ctx.setFillColor(c(0xb0303f)); ctx.fillEllipse(in: CGRect(x: 172, y: 172, width: 680, height: 680))
ctx.setStrokeColor(c(0xffffff)); ctx.setLineWidth(18); ctx.strokeEllipse(in: CGRect(x: 172, y: 172, width: 680, height: 680))
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
let text = NSAttributedString(string: "76", attributes: [.font: NSFont.systemFont(ofSize: 500, weight: .heavy, width: .compressed), .foregroundColor: NSColor.white])
let line = CTLineCreateWithAttributedString(text), box = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
ctx.textPosition = CGPoint(x: 512 - box.midX, y: 512 - box.midY); CTLineDraw(line, ctx)
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
