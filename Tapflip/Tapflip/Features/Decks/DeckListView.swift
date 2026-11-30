import SwiftData
import SwiftUI

struct DeckListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Deck.createdAt, order: .reverse) private var decks: [Deck]

    @State private var isCreatingDeck = false
    @State private var newDeckName = ""
    @State private var renamingDeck: Deck?
    @State private var renamedDeckName = ""
    @State private var deletingDeck: Deck?

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Колоды")
                .navigationDestination(for: Deck.self) { deck in
                    StudyView(deck: deck)
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Новая колода", systemImage: "plus", action: startCreatingDeck)
                    }
                }
                .alert("Новая колода", isPresented: $isCreatingDeck) {
                    TextField("Название", text: $newDeckName)
                    Button("Отмена", role: .cancel) {}
                    Button("Создать", action: createDeck)
                        .disabled(trimmedName(newDeckName).isEmpty)
                }
                .alert("Переименовать колоду", isPresented: isRenamingDeck, presenting: renamingDeck) { deck in
                    TextField("Название", text: $renamedDeckName)
                    Button("Отмена", role: .cancel) {}
                    Button("Сохранить") { rename(deck) }
                        .disabled(trimmedName(renamedDeckName).isEmpty)
                }
                .alert("Удалить колоду?", isPresented: isDeletingDeck, presenting: deletingDeck) { deck in
                    Button("Удалить", role: .destructive) { delete(deck) }
                    Button("Отмена", role: .cancel) {}
                } message: { deck in
                    Text("Колода «\(deck.name)» и все её карточки будут удалены.")
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if decks.isEmpty {
            ContentUnavailableView {
                Label("Пока нет колод", systemImage: "rectangle.stack")
            } actions: {
                Button("Создать колоду", action: startCreatingDeck)
                    .buttonStyle(.borderedProminent)
            }
        } else {
            List(decks) { deck in
                row(for: deck)
            }
        }
    }

    private func row(for deck: Deck) -> some View {
        NavigationLink(value: deck) {
            HStack {
                Text(deck.name)
                Spacer()
                Text(deck.cards.count, format: .number)
                    .foregroundStyle(.secondary)
            }
        }
        .swipeActions {
            Button("Удалить", systemImage: "trash") { deletingDeck = deck }
                .tint(.red)
            Button("Переименовать", systemImage: "pencil") { startRenaming(deck) }
        }
    }

    private var isRenamingDeck: Binding<Bool> {
        Binding(get: { renamingDeck != nil }, set: { if !$0 { renamingDeck = nil } })
    }

    private var isDeletingDeck: Binding<Bool> {
        Binding(get: { deletingDeck != nil }, set: { if !$0 { deletingDeck = nil } })
    }

    private func trimmedName(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func startCreatingDeck() {
        newDeckName = ""
        isCreatingDeck = true
    }

    private func createDeck() {
        let name = trimmedName(newDeckName)
        guard !name.isEmpty else { return }
        modelContext.insert(Deck(name: name))
    }

    private func startRenaming(_ deck: Deck) {
        renamedDeckName = deck.name
        renamingDeck = deck
    }

    private func rename(_ deck: Deck) {
        let name = trimmedName(renamedDeckName)
        guard !name.isEmpty else { return }
        deck.name = name
    }

    private func delete(_ deck: Deck) {
        modelContext.delete(deck)
    }
}

#Preview {
    DeckListView()
        .modelContainer(for: Deck.self, inMemory: true)
}
