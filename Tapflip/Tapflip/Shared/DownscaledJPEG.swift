import Foundation
import ImageIO
import UniformTypeIdentifiers

enum DownscaledJPEG {
    enum Error: Swift.Error {
        case unreadableImage
        case encodingFailed
    }

    private static let maxPixelSize = 1600
    private static let compressionQuality = 0.8

    static func data(from imageData: Data) throws -> Data {
        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions)
        else {
            throw Error.unreadableImage
        }

        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else {
            throw Error.encodingFailed
        }
        let encodingOptions = [kCGImageDestinationLossyCompressionQuality: compressionQuality] as CFDictionary
        CGImageDestinationAddImage(destination, image, encodingOptions)
        guard CGImageDestinationFinalize(destination) else {
            throw Error.encodingFailed
        }
        return output as Data
    }
}
