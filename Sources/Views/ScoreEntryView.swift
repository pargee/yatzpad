import SwiftUI

/// Bottom sheet for entering one score. You type the number (this is the
/// "dumb scorecard" — no dice validation); fixed-score boxes offer a one-tap
/// preset, and every box offers a Scratch (0).
struct ScoreEntryView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let target: EntryTarget

    @State private var text = ""
    @State private var bonusCount = 0
    @FocusState private var fieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                switch target.kind {
                case .category(let c): categoryEditor(c)
                case .yahtzeeBonus: bonusEditor()
                }
            }
            .navigationTitle(target.playerName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
        .onAppear(perform: load)
    }

    // MARK: - Editors

    @ViewBuilder
    private func categoryEditor(_ c: ScoreCategory) -> some View {
        Section {
            HStack {
                TextField("0", text: $text)
                    .keyboardType(.numberPad)
                    .focused($fieldFocused)
                    .font(.system(size: 40, weight: .semibold, design: .rounded))
                    .foregroundStyle(target.accent)
                Text("pts").foregroundStyle(.secondary)
            }
        } header: {
            Text(c.title)
        } footer: {
            Text("Scores as: \(c.hint). Max \(c.maxValue).")
        }

        if !c.presets.isEmpty {
            Section {
                ForEach(c.presets, id: \.self) { v in
                    Button("Score \(v)") { text = "\(v)" }
                }
            }
        }

        Section {
            Button("Scratch (0)") { text = "0" }
            if isSet(c) {
                Button("Clear this box", role: .destructive) {
                    store.setScore(nil, for: c, playerID: target.playerID)
                    dismiss()
                }
            }
        }
    }

    @ViewBuilder
    private func bonusEditor() -> some View {
        Section {
            Stepper(value: $bonusCount, in: 0...20) {
                HStack {
                    Text("Extra Fives of a Kind")
                    Spacer()
                    Text("\(bonusCount)").foregroundStyle(.secondary).monospacedDigit()
                }
            }
        } header: {
            Text("Five-of-a-Kind Bonus")
        } footer: {
            Text("Each extra five-of-a-kind after the first is worth 100. Total: \(bonusCount * 100).")
        }
    }

    // MARK: - State

    private func load() {
        let player = store.game?.players.first { $0.id == target.playerID }
        switch target.kind {
        case .category(let c):
            if let existing = player?.score(for: c) { text = "\(existing)" }
            fieldFocused = true
        case .yahtzeeBonus:
            bonusCount = player?.yahtzeeBonusCount ?? 0
        }
    }

    private func isSet(_ c: ScoreCategory) -> Bool {
        store.game?.players.first { $0.id == target.playerID }?.score(for: c) != nil
    }

    private func save() {
        switch target.kind {
        case .category(let c):
            let trimmed = text.trimmingCharacters(in: .whitespaces)
            if let v = Int(trimmed) {
                store.setScore(min(max(0, v), c.maxValue), for: c, playerID: target.playerID)
            }
        case .yahtzeeBonus:
            store.setYahtzeeBonus(bonusCount, playerID: target.playerID)
        }
        dismiss()
    }
}
