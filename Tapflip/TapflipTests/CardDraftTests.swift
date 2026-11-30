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
}
