import SwiftData
import SwiftUI

struct StudyView: View {
    let deck: Deck

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var session: StudySession<Card>
    @State private var flippedCard: Card?
    @State private var drag: CardDrag?
    @State private var isAddingCard = false

    private static let swipeThreshold: CGFloat = 100
    private static let flyAwayDistance: CGFloat = 600

    init(deck: Deck) {
        self.deck = deck
        _session = State(initialValue: StudySession(cards: deck.cards))
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle(deck.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Новая карточка", systemImage: "plus") { isAddingCard = true }
                }
            }
            .sheet(isPresented: $isAddingCard) {
                CardEditorView(creatingIn: deck) { card in
                    session.append(card)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if session.current != nil {
            VStack(spacing: 28) {
                cardStack
                Text("\(session.position) из \(session.total)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        } else if deck.cards.isEmpty {
            ContentUnavailableView {
                Label("В колоде нет карточек", systemImage: "rectangle.on.rectangle.slash")
            } actions: {
                Button("Добавить карточку") { isAddingCard = true }
                    .buttonStyle(.borderedProminent)
            }
        } else {
            ContentUnavailableView {
                Label("Круг пройден", systemImage: "checkmark.circle")
            } actions: {
                Button("Ещё круг") { session.restart(cards: deck.cards) }
                    .buttonStyle(.borderedProminent)
                Button("К колодам") { dismiss() }
            }
        }
    }

    private var cardStack: some View {
        ZStack {
            ForEach([session.next, session.current].compactMap { $0 }, id: \.stackID) { card in
                let isCurrent = card === session.current
                CardView(card: card, isFlipped: card === flippedCard)
                    .overlay(alignment: .top) { swipeHint(for: card) }
                    .scaleEffect(isCurrent ? 1 : 0.94)
                    .offset(y: isCurrent ? 0 : 36)
                    .offset(x: offset(for: card))
                    .rotationEffect(.degrees(offset(for: card) / 20))
                    .zIndex(isCurrent ? 1 : 0)
                    .allowsHitTesting(isCurrent)
                    .onTapGesture { flip(card) }
                    .gesture(swipeGesture(for: card))
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
    }

    @ViewBuilder
    private func swipeHint(for card: Card) -> some View {
        let offset = offset(for: card)
        if offset != 0 {
            Text(offset < 0 ? "Оставить" : "Убрать")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.thinMaterial, in: Capsule())
                .padding(.top, 20)
                .opacity(min(abs(offset) / Self.swipeThreshold, 1))
        }
    }

    private func offset(for card: Card) -> CGFloat {
        guard let drag, drag.card === card else { return 0 }
        return drag.offset
    }

    private func isLeaving(_ card: Card) -> Bool {
        drag?.card === card && drag?.isLeaving == true
    }

    private func flip(_ card: Card) {
        guard !isLeaving(card) else { return }
        flippedCard = flippedCard === card ? nil : card
    }

    private func swipeGesture(for card: Card) -> some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                guard !isLeaving(card) else { return }
                let isTracking = drag?.card === card
                let isHorizontal = abs(value.translation.width) > abs(value.translation.height)
                guard isTracking || isHorizontal else { return }
                drag = CardDrag(card: card, offset: value.translation.width)
            }
            .onEnded { _ in
                guard drag?.card === card, !isLeaving(card) else { return }
                let offset = offset(for: card)
                if offset <= -Self.swipeThreshold {
                    swipe(card, isRemoving: false)
                } else if offset >= Self.swipeThreshold {
                    swipe(card, isRemoving: true)
                } else {
                    withAnimation(.spring(duration: 0.3)) { drag = nil }
                }
            }
    }

    private func swipe(_ card: Card, isRemoving: Bool) {
        let distance = isRemoving ? Self.flyAwayDistance : -Self.flyAwayDistance
        withAnimation(.easeOut(duration: 0.2)) {
            drag = CardDrag(card: card, offset: distance, isLeaving: true)
        } completion: {
            withAnimation(.spring(duration: 0.3)) {
                if isRemoving {
                    session.remove()
                    deleteFromDeck(card)
                } else {
                    session.keep()
                }
            }
            drag = nil
            flippedCard = nil
        }
    }

    private func deleteFromDeck(_ card: Card) {
        deck.cards.removeAll { $0 === card }
        modelContext.delete(card)
    }
}

private struct CardDrag {
    let card: Card
    var offset: CGFloat
    var isLeaving = false
}

private extension Card {
    var stackID: ObjectIdentifier {
        ObjectIdentifier(self)
    }
}
