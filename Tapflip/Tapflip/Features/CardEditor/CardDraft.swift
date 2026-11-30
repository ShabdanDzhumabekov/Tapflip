import Foundation

struct CardDraft {
    var frontText = ""
    var exampleText = ""
    var backText = ""
    var frontImageData: Data?
    var backImageData: Data?

    var isValid: Bool {
        !frontText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || frontImageData != nil
    }
}

extension CardDraft {
    init(card: Card) {
        self.init(
            frontText: card.frontText,
            exampleText: card.exampleText,
            backText: card.backText,
            frontImageData: card.frontImageData,
            backImageData: card.backImageData
        )
    }

    func apply(to card: Card) {
        card.frontText = frontText.trimmingCharacters(in: .whitespacesAndNewlines)
        card.exampleText = exampleText.trimmingCharacters(in: .whitespacesAndNewlines)
        card.backText = backText.trimmingCharacters(in: .whitespacesAndNewlines)
        card.frontImageData = frontImageData
        card.backImageData = backImageData
    }
}
