import Foundation

struct StudySession<Element> {
    private var round: [Element]
    private var currentIndex = 0
    private var pendingRemovalIndex: Int?

    init(cards: [Element]) {
        var generator = SystemRandomNumberGenerator()
        self.init(cards: cards, using: &generator)
    }

    init<Generator: RandomNumberGenerator>(cards: [Element], using generator: inout Generator) {
        round = cards.shuffled(using: &generator)
    }

    var current: Element? {
        currentIndex < round.count ? round[currentIndex] : nil
    }

    var next: Element? {
        currentIndex + 1 < round.count ? round[currentIndex + 1] : nil
    }

    var isRoundFinished: Bool {
        currentIndex >= round.count
    }

    var position: Int {
        min(currentIndex + 1, round.count)
    }

    var total: Int {
        round.count
    }

    var pendingRemoval: Element? {
        pendingRemovalIndex.map { round[$0] }
    }

    mutating func keep() {
        currentIndex += 1
    }

    mutating func remove() {
        pendingRemovalIndex = currentIndex
        currentIndex += 1
    }

    mutating func undoRemove() {
        guard let pendingRemovalIndex else { return }
        currentIndex = pendingRemovalIndex
        self.pendingRemovalIndex = nil
    }

    mutating func commitRemoval() {
        pendingRemovalIndex = nil
    }

    mutating func append(_ card: Element) {
        round.append(card)
    }

    mutating func restart(cards: [Element]) {
        var generator = SystemRandomNumberGenerator()
        restart(cards: cards, using: &generator)
    }

    mutating func restart<Generator: RandomNumberGenerator>(cards: [Element], using generator: inout Generator) {
        round = cards.shuffled(using: &generator)
        currentIndex = 0
        pendingRemovalIndex = nil
    }
}
