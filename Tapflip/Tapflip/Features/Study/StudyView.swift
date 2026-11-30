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
    @State private var editingCard: Card?
    @State private var flipCount = 0
    @State private var swipeCount = 0

    private static let swipeThreshold: CGFloat = 100
    private static let flyAwayDistance: CGFloat = 600
    private static let undoDuration: Duration = .seconds(5)

    init(deck: Deck) {
        self.deck = deck
        _session = State(initialValue: StudySession(cards: deck.cards))
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .overlay(alignment: .bottom) { undoBanner }
            .navigationTitle(deck.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button("Редактировать карточку", systemImage: "pencil") { editingCard = session.current }
                        .disabled(session.current == nil)
                    Button("Новая карточка", systemImage: "plus") { isAddingCard = true }
                }
            }
            .sheet(isPresented: $isAddingCard) {
                CardEditorView(creatingIn: deck) { card in
                    session.append(card)
                }
            }
            .sheet(item: $editingCard) { card in
                CardEditorView(editing: card)
            }
            .task(id: session.pendingRemoval.map { ObjectIdentifier($0) }) {
                await finalizePendingRemovalAfterDelay()
            }
            .onDisappear(perform: finalizePendingRemoval)
            .sensoryFeedback(.impact(weight: .light), trigger: flipCount)
            .sensoryFeedback(.impact(weight: .light), trigger: swipeCount)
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
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 88)
        } else if remainingCards.isEmpty {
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
                Button("Ещё круг", action: startNextRound)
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
                    .accessibilityHidden(!isCurrent)
                    .accessibilityAction(named: "Перевернуть") { flip(card) }
                    .accessibilityAction(named: "Оставить") { swipe(card, isRemoving: false) }
                    .accessibilityAction(named: "Убрать") { swipe(card, isRemoving: true) }
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
    }

    @ViewBuilder
    private var undoBanner: some View {
        if session.pendingRemoval != nil {
            HStack {
                Text("Карточка убрана")
                Spacer()
                Button("Отменить", action: undoRemoval)
                    .bold()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(.regularMaterial, in: Capsule())
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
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

    private var remainingCards: [Card] {
        deck.cards.filter { $0 !== session.pendingRemoval }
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
        flipCount += 1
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
        guard !isLeaving(card) else { return }
        swipeCount += 1
        let distance = isRemoving ? Self.flyAwayDistance : -Self.flyAwayDistance
        withAnimation(.easeOut(duration: 0.2)) {
            drag = CardDrag(card: card, offset: distance, isLeaving: true)
        } completion: {
            /* Undo may have been tapped while the card was flying away. */
            guard session.current === card else {
                drag = nil
                return
            }
            withAnimation(.spring(duration: 0.3)) {
                finalizePendingRemoval()
                if isRemoving {
                    session.remove()
                } else {
                    session.keep()
                }
            }
            drag = nil
            flippedCard = nil
        }
    }

    private func undoRemoval() {
        withAnimation(.spring(duration: 0.3)) {
            session.undoRemove()
            flippedCard = nil
        }
    }

    private func startNextRound() {
        finalizePendingRemoval()
        session.restart(cards: deck.cards)
    }

    private func finalizePendingRemovalAfterDelay() async {
        guard session.pendingRemoval != nil,
              (try? await Task.sleep(for: Self.undoDuration)) != nil
        else { return }
        withAnimation { finalizePendingRemoval() }
    }

    private func finalizePendingRemoval() {
        guard let card = session.pendingRemoval else { return }
        session.commitRemoval()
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
