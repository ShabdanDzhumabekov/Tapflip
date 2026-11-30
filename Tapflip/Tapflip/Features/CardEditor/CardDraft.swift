import Foundation

struct CardDraft {
    var frontText = ""
    var exampleText = ""
    var backText = ""

    var isValid: Bool {
        !frontText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

extension CardDraft {
    init(card: Card) {
        self.init(frontText: card.frontText, exampleText: card.exampleText, backText: card.backText)
    }

    func apply(to card: Card) {
        card.frontText = frontText.trimmingCharacters(in: .whitespacesAndNewlines)
        card.exampleText = exampleText.trimmingCharacters(in: .whitespacesAndNewlines)
        card.backText = backText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
