import SwiftUI

/// Results screen shown when every box is filled. Ranks players, crowns the
/// winner, and offers a rematch.
struct WinnerView: View {
    @Environment(\.dismiss) private var dismiss
    let game: Game
    var onNewGame: () -> Void

    /// Accent color for a player, matched to seating order on the scorecard.
    private func accent(for player: Player) -> Color {
        let idx = game.players.firstIndex(where: { $0.id == player.id }) ?? 0
        return Theme.accent(idx)
    }

    private var ranking: [Player] { game.ranking }
    private var winner: Player? { ranking.first }

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 22) {
                header

                VStack(spacing: 10) {
                    ForEach(Array(ranking.enumerated()), id: \.element.id) { place, player in
                        rankRow(place: place, player: player)
                    }
                }

                Spacer(minLength: 0)

                VStack(spacing: 12) {
                    Button {
                        dismiss()
                        onNewGame()
                    } label: {
                        Text("New Game")
                            .font(Theme.rounded(18, .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .foregroundStyle(.white)
                    }
                    Button("Back to Scorecard") { dismiss() }
                        .font(Theme.rounded(16, .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding(24)
            .padding(.top, 12)
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 54))
                .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.30))
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
            Text(winner.map { "\($0.name) wins!" } ?? "Game Over")
                .font(Theme.rounded(30, .heavy))
                .foregroundStyle(.white)
            if let winner {
                Text("\(winner.grandTotal) points")
                    .font(Theme.rounded(17, .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(.top, 8)
    }

    private func rankRow(place: Int, player: Player) -> some View {
        let color = accent(for: player)
        return HStack(spacing: 14) {
            Text(medal(place))
                .font(.system(size: 26))
                .frame(width: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(player.name)
                    .font(Theme.rounded(18, .bold))
                Text("Upper \(player.upperTotal) · Lower \(player.lowerSubtotal + player.yahtzeeBonusTotal)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(player.grandTotal)")
                .font(Theme.rounded(24, .heavy))
                .foregroundStyle(color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 6)
                .padding(.vertical, 8)
                .padding(.leading, 4)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(place == 0 ? Theme.gold : Color.white.opacity(0.06), lineWidth: place == 0 ? 2.5 : 1)
        )
    }

    private func medal(_ place: Int) -> String {
        switch place {
        case 0: "🥇"
        case 1: "🥈"
        case 2: "🥉"
        default: "\(place + 1)."
        }
    }
}
