import Foundation
import SwiftData

@Model
final class Deck {
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Card.deck)
    var cards: [Card] = []

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
    }
}
