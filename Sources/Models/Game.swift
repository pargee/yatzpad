import Foundation

/// One player's scorecard column. Scores are keyed by `ScoreCategory.rawValue`
/// so the whole game encodes cleanly to JSON for persistence.
struct Player: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var scores: [String: Int] = [:]
    var yahtzeeBonusCount: Int = 0

    func score(for category: ScoreCategory) -> Int? {
        scores[category.rawValue]
    }

    var upperSubtotal: Int {
        ScoreCategory.upper.reduce(0) { $0 + (scores[$1.rawValue] ?? 0) }
    }
    var upperBonus: Int { upperSubtotal >= 63 ? 35 : 0 }
    var upperTotal: Int { upperSubtotal + upperBonus }

    var lowerSubtotal: Int {
        ScoreCategory.lower.reduce(0) { $0 + (scores[$1.rawValue] ?? 0) }
    }
    var yahtzeeBonusTotal: Int { yahtzeeBonusCount * 100 }

    var grandTotal: Int { upperTotal + lowerSubtotal + yahtzeeBonusTotal }

    var filledCount: Int { scores.count }
    var isComplete: Bool { scores.count >= ScoreCategory.allCases.count }
}

extension ScoreCategory {
    static var totalBoxes: Int { allCases.count }
}

struct Game: Codable {
    var players: [Player]
    var createdAt: Date

    var isComplete: Bool { !players.isEmpty && players.allSatisfy(\.isComplete) }

    /// Player currently in the lead (ties resolve to the first such player).
    var leaderID: Player.ID? {
        players.max(by: { $0.grandTotal < $1.grandTotal })?.id
    }

    /// Players ordered highest score first — used for the results screen.
    var ranking: [Player] {
        players.sorted { $0.grandTotal > $1.grandTotal }
    }
}
