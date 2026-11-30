import Foundation
import Testing
import UIKit
@testable import Tapflip

@MainActor
struct DownscaledJPEGTests {
    @Test func unreadableDataThrowsUnreadableImage() {
        #expect(throws: DownscaledJPEG.Error.unreadableImage) {
            try DownscaledJPEG.data(from: Data("not an image".utf8))
        }
    }

    @Test(arguments: zip(
        [CGSize(width: 3200, height: 2000), CGSize(width: 2000, height: 4000)],
        [CGSize(width: 1600, height: 1000), CGSize(width: 800, height: 1600)]
    ))
    func largeImageIsDownscaledToLongSideOf1600(sourceSize: CGSize, expectedSize: CGSize) throws {
        let source = pngData(size: sourceSize)

        let downscaled = try DownscaledJPEG.data(from: source)

        #expect(try pixelSize(of: downscaled) == expectedSize)
    }

    @Test func smallImageKeepsItsSize() throws {
        let source = pngData(size: CGSize(width: 800, height: 600))

        let downscaled = try DownscaledJPEG.data(from: source)

        #expect(try pixelSize(of: downscaled) == CGSize(width: 800, height: 600))
    }

    @Test func resultIsJPEG() throws {
        let source = pngData(size: CGSize(width: 800, height: 600))

        let downscaled = try DownscaledJPEG.data(from: source)

        #expect(downscaled.prefix(3) == Data([0xFF, 0xD8, 0xFF]))
    }
}

private func pngData(size: CGSize) -> Data {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format).pngData { context in
        UIColor.systemTeal.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

private func pixelSize(of imageData: Data) throws -> CGSize {
    let image = try #require(UIImage(data: imageData))
    return CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
}
