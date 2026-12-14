import Foundation
import Observation

/// Holds the single in-progress game and persists it to UserDefaults so a
/// game survives backgrounding or a relaunch mid-round — important for a
/// grab-and-go scorer.
@Observable
final class GameStore {
    var game: Game? {
        didSet { persist() }
    }

    private let key = "currentGame"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(Game.self, from: data) {
            game = decoded
        }
    }

    func newGame(playerNames: [String]) {
        let players = playerNames
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { Player(name: $0) }
        game = Game(players: players, createdAt: Date())
    }

    func endGame() {
        game = nil
    }

    /// Set (or clear, when `value` is nil) a category score for one player.
    func setScore(_ value: Int?, for category: ScoreCategory, playerID: Player.ID) {
        mutatePlayer(playerID) { player in
            if let value {
                player.scores[category.rawValue] = value
            } else {
                player.scores.removeValue(forKey: category.rawValue)
            }
        }
    }

    func setYahtzeeBonus(_ count: Int, playerID: Player.ID) {
        mutatePlayer(playerID) { $0.yahtzeeBonusCount = max(0, count) }
    }

    private func mutatePlayer(_ id: Player.ID, _ change: (inout Player) -> Void) {
        guard var g = game, let idx = g.players.firstIndex(where: { $0.id == id }) else { return }
        change(&g.players[idx])
        game = g
    }

    private func persist() {
        if let game, let data = try? JSONEncoder().encode(game) {
            UserDefaults.standard.set(data, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
