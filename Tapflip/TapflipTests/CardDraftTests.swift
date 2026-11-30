import Foundation
import Testing
@testable import Tapflip

@MainActor
struct CardDraftTests {
    @Test func draftWithFrontTextIsValid() {
        let draft = CardDraft(frontText: "la casa")

        #expect(draft.isValid)
    }

    @Test(arguments: ["", "   ", " \n\t "])
    func draftWithBlankFrontTextIsInvalid(frontText: String) {
        let draft = CardDraft(frontText: frontText)

        #expect(!draft.isValid)
    }

    @Test func draftWithOnlyExampleIsInvalid() {
        let draft = CardDraft(exampleText: "Mi casa es tu casa.", backText: "дом")

        #expect(!draft.isValid)
    }

    @Test func draftWithFrontImageAndNoTextIsValid() {
        let draft = CardDraft(frontImageData: Data([0xFF, 0xD8]))

        #expect(draft.isValid)
    }

    @Test func draftWithOnlyBackImageIsInvalid() {
        let draft = CardDraft(backText: "дом", backImageData: Data([0xFF, 0xD8]))

        #expect(!draft.isValid)
    }
}
