import Testing
@testable import Tapflip

@MainActor
struct StudySessionTests {
    @Test func roundStartsWithFirstCardOfShuffledOrder() {
        let (session, order) = sessionWithKnownOrder(of: Array(1...10))

        #expect(session.current == order[0])
    }

    @Test func keepShowsNextCardOfShuffledOrder() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))

        session.keep()

        #expect(session.current == order[1])
    }

    @Test func keepOnLastCardFinishesRound() {
        var session = StudySession(cards: [1])

        session.keep()

        #expect(session.current == nil)
        #expect(session.isRoundFinished)
    }

    @Test func counterStartsAtFirstOfAllCards() {
        let session = StudySession(cards: Array(1...12))

        #expect(session.position == 1)
        #expect(session.total == 12)
    }

    @Test func emptyDeckHasFinishedRound() {
        let session = StudySession<Int>(cards: [])

        #expect(session.current == nil)
        #expect(session.isRoundFinished)
    }

    @Test func emptyDeckCounterIsZero() {
        let session = StudySession<Int>(cards: [])

        #expect(session.position == 0)
        #expect(session.total == 0)
    }

    @Test func removeShowsNextCardOfShuffledOrder() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...12))

        session.remove()

        #expect(session.current == order[1])
    }

    @Test func removedCardCountsAsPassed() {
        var session = StudySession(cards: Array(1...12))

        session.remove()

        #expect(session.position == 2)
        #expect(session.total == 12)
    }

    @Test func removeOnLastCardFinishesRound() {
        var session = StudySession(cards: [1])

        session.remove()

        #expect(session.current == nil)
        #expect(session.isRoundFinished)
    }

    @Test func nextIsCardAfterCurrentInShuffledOrder() {
        let (session, order) = sessionWithKnownOrder(of: Array(1...10))

        #expect(session.next == order[1])
    }

    @Test func lastCardHasNoNext() {
        let session = StudySession(cards: [1])

        #expect(session.next == nil)
    }

    @Test func appendIncreasesTotalAndKeepsPosition() {
        var session = StudySession(cards: Array(1...12))
        session.remove()

        session.append(13)

        #expect(session.position == 2)
        #expect(session.total == 13)
    }

    @Test func appendedCardComesAtEndOfRound() {
        var session = StudySession(cards: [1, 2])

        session.append(3)
        session.keep()
        session.keep()

        #expect(session.current == 3)
    }

    @Test func appendAfterRoundFinishedMakesCardCurrent() {
        var session = StudySession(cards: [1])
        session.keep()

        session.append(2)

        #expect(session.current == 2)
        #expect(session.position == 2)
        #expect(session.total == 2)
    }

    @Test func appendToEmptyDeckMakesCardCurrent() {
        var session = StudySession<Int>(cards: [])

        session.append(1)

        #expect(session.current == 1)
        #expect(session.position == 1)
        #expect(session.total == 1)
    }

    @Test func restartBeginsNewShuffledRound() {
        let cards = Array(1...10)
        var session = StudySession(cards: [1])
        session.keep()
        var sessionGenerator = SeededGenerator(seed: 3)
        var orderGenerator = SeededGenerator(seed: 3)

        session.restart(cards: cards, using: &sessionGenerator)

        #expect(session.current == cards.shuffled(using: &orderGenerator)[0])
    }

    @Test func restartResetsCounter() {
        var session = StudySession(cards: [1, 2])
        session.keep()
        session.keep()

        session.restart(cards: [1, 2, 3])

        #expect(session.position == 1)
        #expect(session.total == 3)
    }

    @Test func removedCardWaitsForCommit() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))

        session.remove()

        #expect(session.pendingRemoval == order[0])
    }

    @Test func undoRemoveReturnsRemovedCardAsCurrent() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))
        session.remove()

        session.undoRemove()

        #expect(session.current == order[0])
        #expect(session.pendingRemoval == nil)
    }

    @Test func undoRemoveRestoresCounter() {
        var session = StudySession(cards: Array(1...12))
        session.remove()

        session.undoRemove()

        #expect(session.position == 1)
        #expect(session.total == 12)
    }

    @Test func undoRemoveOnLastCardResumesRound() {
        var session = StudySession(cards: [1])
        session.remove()

        session.undoRemove()

        #expect(session.current == 1)
        #expect(!session.isRoundFinished)
    }

    @Test func commitRemovalClearsPendingRemoval() {
        var session = StudySession(cards: Array(1...10))
        session.remove()

        session.commitRemoval()

        #expect(session.pendingRemoval == nil)
    }

    @Test func undoAfterCommitKeepsCurrentCard() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))
        session.remove()
        session.commitRemoval()

        session.undoRemove()

        #expect(session.current == order[1])
    }

    @Test func twoRemovesInARowAllowUndoOfLastOnly() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))
        session.remove()
        session.remove()

        session.undoRemove()

        #expect(session.current == order[1])
        #expect(session.position == 2)
        #expect(session.pendingRemoval == nil)
    }

    @Test func restartClearsPendingRemoval() {
        var session = StudySession(cards: [1, 2])
        session.remove()

        session.restart(cards: [2])

        #expect(session.pendingRemoval == nil)
    }

    @Test func undoWithoutRemovalKeepsCurrentCard() {
        var (session, order) = sessionWithKnownOrder(of: Array(1...10))
        session.keep()

        session.undoRemove()

        #expect(session.current == order[1])
    }
}

private func sessionWithKnownOrder(of cards: [Int]) -> (session: StudySession<Int>, order: [Int]) {
    var sessionGenerator = SeededGenerator(seed: 7)
    var orderGenerator = SeededGenerator(seed: 7)
    let session = StudySession(cards: cards, using: &sessionGenerator)
    return (session, cards.shuffled(using: &orderGenerator))
}

private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}
