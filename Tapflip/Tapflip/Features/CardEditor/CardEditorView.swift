import SwiftData
import SwiftUI

struct CardEditorView: View {
    private enum Mode {
        case creating(Deck)
        case editing(Card)
    }

    private let mode: Mode
    private let onCreate: (Card) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CardDraft
    @FocusState private var isFrontTextFocused: Bool

    init(creatingIn deck: Deck, onCreate: @escaping (Card) -> Void = { _ in }) {
        mode = .creating(deck)
        self.onCreate = onCreate
        _draft = State(initialValue: CardDraft())
    }

    init(editing card: Card) {
        mode = .editing(card)
        onCreate = { _ in }
        _draft = State(initialValue: CardDraft(card: card))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Передняя сторона") {
                    TextField("Слово или термин", text: $draft.frontText, axis: .vertical)
                        .focused($isFrontTextFocused)
                    TextField("Пример", text: $draft.exampleText, axis: .vertical)
                }
                Section("Задняя сторона") {
                    TextField("Перевод или ответ", text: $draft.backText, axis: .vertical)
                }
                if isCreating {
                    Section {
                        Button("Сохранить и добавить ещё", action: saveAndAddAnother)
                            .disabled(!draft.isValid)
                    }
                }
            }
            .navigationTitle(isCreating ? "Новая карточка" : "Карточка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово", action: saveAndClose)
                        .disabled(!draft.isValid)
                }
            }
        }
    }

    private var isCreating: Bool {
        if case .creating = mode { true } else { false }
    }

    private func saveAndClose() {
        save()
        dismiss()
    }

    private func saveAndAddAnother() {
        save()
        draft = CardDraft()
        isFrontTextFocused = true
    }

    private func save() {
        switch mode {
        case .creating(let deck):
            let card = Card(frontText: "", exampleText: "", backText: "")
            draft.apply(to: card)
            modelContext.insert(card)
            deck.cards.append(card)
            onCreate(card)
        case .editing(let card):
            draft.apply(to: card)
        }
    }
}
