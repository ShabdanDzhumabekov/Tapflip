import Foundation
import SwiftData

@Model
final class Card {
    var frontText: String
    var exampleText: String
    var backText: String
    @Attribute(.externalStorage) var frontImageData: Data?
    @Attribute(.externalStorage) var backImageData: Data?
    var createdAt: Date
    var deck: Deck?

    init(
        frontText: String,
        exampleText: String,
        backText: String,
        frontImageData: Data? = nil,
        backImageData: Data? = nil,
        createdAt: Date = .now
    ) {
        self.frontText = frontText
        self.exampleText = exampleText
        self.backText = backText
        self.frontImageData = frontImageData
        self.backImageData = backImageData
        self.createdAt = createdAt
    }
}
