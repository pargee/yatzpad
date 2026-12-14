import Foundation

/// The 13 scoring boxes on a Yatz-style dice scorecard.
enum ScoreCategory: String, CaseIterable, Codable, Identifiable {
    case ones, twos, threes, fours, fives, sixes
    case threeOfAKind, fourOfAKind, fullHouse, smallStraight, largeStraight, yahtzee, chance

    var id: String { rawValue }

    var isUpper: Bool {
        switch self {
        case .ones, .twos, .threes, .fours, .fives, .sixes: return true
        default: return false
        }
    }

    var title: String {
        switch self {
        case .ones: "Ones"
        case .twos: "Twos"
        case .threes: "Threes"
        case .fours: "Fours"
        case .fives: "Fives"
        case .sixes: "Sixes"
        case .threeOfAKind: "3 of a Kind"
        case .fourOfAKind: "4 of a Kind"
        case .fullHouse: "Full House"
        case .smallStraight: "Sm. Straight"
        case .largeStraight: "Lg. Straight"
        case .yahtzee: "Five of a Kind"
        case .chance: "Chance"
        }
    }

    /// Short reminder of how the box scores.
    var hint: String {
        switch self {
        case .ones: "Count & add 1s"
        case .twos: "Count & add 2s"
        case .threes: "Count & add 3s"
        case .fours: "Count & add 4s"
        case .fives: "Count & add 5s"
        case .sixes: "Count & add 6s"
        case .threeOfAKind: "Sum of all dice"
        case .fourOfAKind: "Sum of all dice"
        case .fullHouse: "25"
        case .smallStraight: "30"
        case .largeStraight: "40"
        case .yahtzee: "50"
        case .chance: "Sum of all dice"
        }
    }

    /// SF Symbol die face for the six upper boxes; nil for lower boxes.
    var dieSymbol: String? {
        switch self {
        case .ones: "die.face.1"
        case .twos: "die.face.2"
        case .threes: "die.face.3"
        case .fours: "die.face.4"
        case .fives: "die.face.5"
        case .sixes: "die.face.6"
        default: nil
        }
    }

    /// The single fixed value for boxes that always score the same amount,
    /// enabling one-tap entry. nil when the value depends on the dice.
    var fixedValue: Int? {
        switch self {
        case .fullHouse: 25
        case .smallStraight: 30
        case .largeStraight: 40
        case .yahtzee: 50
        default: nil
        }
    }

    /// One-tap values offered in the entry sheet for fixed-score boxes.
    var presets: [Int] {
        switch self {
        case .fullHouse: [25]
        case .smallStraight: [30]
        case .largeStraight: [40]
        case .yahtzee: [50]
        default: []
        }
    }

    /// Highest legal value — used to catch obvious typos, not to enforce rules.
    var maxValue: Int {
        switch self {
        case .ones: 5
        case .twos: 10
        case .threes: 15
        case .fours: 20
        case .fives: 25
        case .sixes: 30
        case .threeOfAKind, .fourOfAKind, .chance: 30
        case .fullHouse: 25
        case .smallStraight: 30
        case .largeStraight: 40
        case .yahtzee: 50
        }
    }

    static let upper: [ScoreCategory] = allCases.filter(\.isUpper)
    static let lower: [ScoreCategory] = allCases.filter { !$0.isUpper }
}
