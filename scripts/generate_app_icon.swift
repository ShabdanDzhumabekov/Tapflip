import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let side = 1024
let accentColor = CGColor(srgbRed: 0x58 / 255, green: 0x56 / 255, blue: 0xD6 / 255, alpha: 1)

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data("usage: generate_app_icon.swift <output.png>\n".utf8))
    exit(64)
}
let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])

guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
      let font = CTFontCreateUIFontForLanguage(.emphasizedSystem, 680, nil),
      let context = CGContext(
    data: nil,
    width: side,
    height: side,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
) else {
    fatalError("Cannot create bitmap context or system font")
}

context.setFillColor(accentColor)
context.fill(CGRect(x: 0, y: 0, width: side, height: side))

let attributes: [NSAttributedString.Key: Any] = [
    NSAttributedString.Key(kCTFontAttributeName as String): font,
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 1, alpha: 1),
]
let line = CTLineCreateWithAttributedString(NSAttributedString(string: "T", attributes: attributes))
let glyphBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
context.textPosition = CGPoint(
    x: (CGFloat(side) - glyphBounds.width) / 2 - glyphBounds.minX,
    y: (CGFloat(side) - glyphBounds.height) / 2 - glyphBounds.minY
)
CTLineDraw(line, context)

guard let image = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(outputURL as CFURL, UTType.png.identifier as CFString, 1, nil)
else {
    fatalError("Cannot prepare PNG output")
}
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else {
    fatalError("Cannot write \(outputURL.path)")
}
print("Wrote \(outputURL.path)")
