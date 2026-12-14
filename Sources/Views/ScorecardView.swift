import SwiftUI

/// Which box the entry sheet is editing.
struct EntryTarget: Identifiable {
    enum Kind {
        case category(ScoreCategory)
        case yahtzeeBonus
    }
    let playerID: Player.ID
    let playerName: String
    let accent: Color
    let kind: Kind

    var id: String {
        switch kind {
        case .category(let c): "\(playerID)-\(c.rawValue)"
        case .yahtzeeBonus: "\(playerID)-bonus"
        }
    }
}

/// One row of the scorecard grid. Both the pinned label column and every
/// player column iterate this same list, so rows stay aligned by construction.
private enum ScoreRow: Identifiable {
    case sectionHeader(String)
    case category(ScoreCategory)
    case upperBonus
    case upperTotal
    case yahtzeeBonus
    case grandTotal

    var id: String {
        switch self {
        case .sectionHeader(let s): "hdr-\(s)"
        case .category(let c): c.rawValue
        case .upperBonus: "upperBonus"
        case .upperTotal: "upperTotal"
        case .yahtzeeBonus: "yahtzeeBonus"
        case .grandTotal: "grandTotal"
        }
    }

    var isTotal: Bool {
        switch self {
        case .upperTotal, .grandTotal: true
        default: false
        }
    }
}

struct ScorecardView: View {
    @Environment(GameStore.self) private var store
    @State private var entry: EntryTarget?
    @State private var confirmNewGame = false
    @State private var showResults = false
    @State private var resultsDismissed = false

    private let labelWidth: CGFloat = 122
    private let minColWidth: CGFloat = 78
    private let rowHeight: CGFloat = 44
    private let headerHeight: CGFloat = 84
    private let cardInset: CGFloat = 14

    private var rows: [ScoreRow] {
        var r: [ScoreRow] = [.sectionHeader("Upper Section")]
        r += ScoreCategory.upper.map { .category($0) }
        r += [.upperBonus, .upperTotal, .sectionHeader("Lower Section")]
        r += ScoreCategory.lower.map { .category($0) }
        r += [.yahtzeeBonus, .grandTotal]
        return r
    }

    var body: some View {
        GeometryReader { geo in
            if let game = store.game {
                let cardWidth = geo.size.width - cardInset * 2
                let colWidth = columnWidth(for: game.players.count, cardWidth: cardWidth)
                ScrollView(.vertical, showsIndicators: false) {
                    card(game, colWidth: colWidth)
                        .padding(cardInset)
                }
            } else {
                Color.clear
            }
        }
        .background(AppBackground())
        .navigationTitle("Scorecard")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if store.game?.isComplete == true {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showResults = true } label: { Image(systemName: "trophy.fill") }
                        .tint(.white)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("New Game") { confirmNewGame = true }
                    .tint(.white)
            }
        }
        .confirmationDialog("Start a new game? This clears the current scorecard.",
                            isPresented: $confirmNewGame, titleVisibility: .visible) {
            Button("New Game", role: .destructive) { store.endGame() }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(item: $entry) { target in
            ScoreEntryView(target: target)
        }
        .sheet(isPresented: $showResults, onDismiss: { resultsDismissed = true }) {
            if let game = store.game {
                WinnerView(game: game) { store.endGame() }
            }
        }
        .onChange(of: store.game?.isComplete) { _, complete in
            if complete == true {
                if !resultsDismissed { showResults = true }
            } else {
                resultsDismissed = false   // fresh game — allow results again
            }
        }
        .onAppear {
            if store.game?.isComplete == true && !resultsDismissed { showResults = true }
        }
    }

    private func columnWidth(for count: Int, cardWidth: CGFloat) -> CGFloat {
        let available = cardWidth - labelWidth
        return max(minColWidth, (available / CGFloat(count)).rounded(.down))
    }

    // MARK: - Card

    private func card(_ game: Game, colWidth: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 0) {
            labelColumn
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(game.players.enumerated()), id: \.element.id) { index, player in
                        playerColumn(
                            player,
                            colWidth: colWidth,
                            accent: Theme.accent(index),
                            showLeadingRule: index > 0,
                            isLeader: game.players.count > 1
                                && game.leaderID == player.id
                                && player.grandTotal > 0
                        )
                    }
                }
            }
        }
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.45), radius: 18, y: 10)
    }

    // MARK: - Label column (pinned)

    private var labelColumn: some View {
        VStack(spacing: 0) {
            HStack(spacing: 5) {
                Image(systemName: "die.face.5.fill").font(.caption)
                Text("Category").font(Theme.rounded(13, .bold))
            }
            .foregroundStyle(.secondary)
            .frame(width: labelWidth, height: headerHeight, alignment: .leading)
            .padding(.leading, 14)

            ForEach(rows) { row in
                labelCell(row)
                    .frame(width: labelWidth, height: rowHeight, alignment: .leading)
                    .background(rowBackground(row))
                    .overlay(rowSeparator(row), alignment: .bottom)
            }
        }
        .overlay(
            Rectangle().fill(Color(.separator).opacity(0.5)).frame(width: 0.5),
            alignment: .trailing
        )
    }

    @ViewBuilder
    private func labelCell(_ row: ScoreRow) -> some View {
        switch row {
        case .sectionHeader(let s):
            Text(s.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
                .tracking(0.6)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .category(let c):
            if let symbol = c.dieSymbol {
                // Upper boxes: die face + name only — the icon says it all.
                HStack(spacing: 9) {
                    Image(systemName: symbol)
                        .font(.system(size: 19))
                        .foregroundStyle(.secondary)
                    Text(c.title).font(Theme.rounded(16, .medium))
                }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                twoLineLabel(c.title, c.hint)
            }
        case .upperBonus:
            twoLineLabel("Bonus", "if upper ≥ 63")
        case .upperTotal:
            Text("Upper Total")
                .font(Theme.rounded(15, .bold))
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .yahtzeeBonus:
            twoLineLabel("Five-of-a-Kind Bonus", "+100 each")
        case .grandTotal:
            Text("TOTAL")
                .font(Theme.rounded(16, .heavy))
                .tracking(0.6)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func twoLineLabel(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(Theme.rounded(15, .medium))
            Text(subtitle).font(.caption2).foregroundStyle(.tertiary)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Player column

    private func playerColumn(_ player: Player, colWidth: CGFloat, accent: Color,
                              showLeadingRule: Bool, isLeader: Bool) -> some View {
        VStack(spacing: 0) {
            playerHeader(player, colWidth: colWidth, accent: accent, isLeader: isLeader)

            ForEach(rows) { row in
                valueCell(row, player: player, accent: accent)
                    .frame(width: colWidth, height: rowHeight)
                    .background(rowBackground(row))
                    .overlay(rowSeparator(row), alignment: .bottom)
            }
        }
        .background(accent.opacity(0.035))
        .overlay(alignment: .leading) {
            if showLeadingRule {
                Rectangle().fill(Color(.separator).opacity(0.3)).frame(width: 0.5)
            }
        }
    }

    private func playerHeader(_ player: Player, colWidth: CGFloat, accent: Color, isLeader: Bool) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 3) {
                if isLeader {
                    Image(systemName: "crown.fill").font(.system(size: 9))
                        .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.4))
                }
                Text(player.name)
                    .font(Theme.rounded(14, .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
            Text("\(player.grandTotal)")
                .font(Theme.rounded(24, .heavy))
                .foregroundStyle(.white)
            progressBar(filled: player.filledCount, width: colWidth - 26)
        }
        .padding(.horizontal, 4)
        .frame(width: colWidth, height: headerHeight)
        .background(
            LinearGradient(colors: [accent, accent.opacity(0.82)],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    private func progressBar(filled: Int, width: CGFloat) -> some View {
        let total = CGFloat(ScoreCategory.totalBoxes)
        let fraction = min(1, CGFloat(filled) / total)
        return ZStack(alignment: .leading) {
            Capsule().fill(.white.opacity(0.3)).frame(width: width, height: 4)
            Capsule().fill(.white).frame(width: max(4, width * fraction), height: 4)
        }
        .frame(width: width, alignment: .leading)
    }

    // MARK: - Value cells

    @ViewBuilder
    private func valueCell(_ row: ScoreRow, player: Player, accent: Color) -> some View {
        switch row {
        case .sectionHeader:
            Color.clear
        case .category(let c):
            let value = player.score(for: c)
            if let fixed = c.fixedValue {
                Menu {
                    Button("Score \(fixed)") { store.setScore(fixed, for: c, playerID: player.id) }
                    Button("Scratch (0)") { store.setScore(0, for: c, playerID: player.id) }
                    if value != nil {
                        Button("Clear box", role: .destructive) {
                            store.setScore(nil, for: c, playerID: player.id)
                        }
                    }
                } label: {
                    scoreChip(value, accent: accent)
                }
            } else {
                Button {
                    entry = EntryTarget(playerID: player.id, playerName: player.name,
                                        accent: accent, kind: .category(c))
                } label: {
                    scoreChip(value, accent: accent)
                }
                .buttonStyle(.plain)
            }
        case .upperBonus:
            plainValue(player.upperBonus, muted: player.upperBonus == 0)
        case .upperTotal:
            plainValue(player.upperTotal, weight: .bold)
        case .yahtzeeBonus:
            Button {
                entry = EntryTarget(playerID: player.id, playerName: player.name,
                                    accent: accent, kind: .yahtzeeBonus)
            } label: {
                scoreChip(player.yahtzeeBonusTotal == 0 ? nil : player.yahtzeeBonusTotal, accent: accent)
            }
            .buttonStyle(.plain)
        case .grandTotal:
            Text("\(player.grandTotal)")
                .font(Theme.rounded(19, .heavy))
                .foregroundStyle(accent)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// A filled score sits in a soft accent-tinted chip; an empty box shows a
    /// faint dashed outline inviting a tap.
    private func scoreChip(_ value: Int?, accent: Color) -> some View {
        Group {
            if let value {
                Text("\(value)")
                    .font(Theme.rounded(17, .bold))
                    .foregroundStyle(accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(accent.opacity(0.18),
                                in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1))
            } else {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
                    .foregroundStyle(Color(.quaternaryLabel))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(Image(systemName: "plus").font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(.quaternaryLabel)))
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }

    private func plainValue(_ value: Int, weight: Font.Weight = .medium, muted: Bool = false) -> some View {
        Text("\(value)")
            .font(Theme.rounded(16, weight))
            .foregroundStyle(muted ? Color(.tertiaryLabel) : .primary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Row styling (shared by label + player columns for alignment)

    private func rowBackground(_ row: ScoreRow) -> Color {
        switch row {
        case .sectionHeader: Color.white.opacity(0.045)
        case .upperTotal, .grandTotal: Color.white.opacity(0.07)
        default: Color.clear
        }
    }

    @ViewBuilder
    private func rowSeparator(_ row: ScoreRow) -> some View {
        switch row {
        case .sectionHeader:
            EmptyView()
        default:
            Rectangle()
                .fill(Color(.separator).opacity(row.isTotal ? 0.45 : 0.22))
                .frame(height: 0.5)
        }
    }
}
