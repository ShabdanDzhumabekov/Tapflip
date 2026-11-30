import SwiftData
import SwiftUI

struct StudyView: View {
    let deck: Deck

    @State private var isAddingCard = false
    @State private var editingCard: Card?

    var body: some View {
        List(deck.cards.sorted { $0.createdAt < $1.createdAt }) { card in
            Button {
                editingCard = card
            } label: {
                VStack(alignment: .leading) {
                    Text(card.frontText)
                    Text(card.backText)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(deck.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Новая карточка", systemImage: "plus") { isAddingCard = true }
            }
        }
        .sheet(isPresented: $isAddingCard) {
            CardEditorView(creatingIn: deck)
        }
        .sheet(item: $editingCard) { card in
            CardEditorView(editing: card)
        }
    }
}
