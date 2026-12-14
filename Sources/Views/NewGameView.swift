import SwiftUI

struct NewGameView: View {
    @Environment(GameStore.self) private var store
    @State private var names: [String] = ["", ""]
    @FocusState private var focused: Int?

    private let maxPlayers = 6

    var body: some View {
        Form {
            Section {
                brandHeader
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            Section {
                ForEach(names.indices, id: \.self) { i in
                    HStack {
                        Text("\(i + 1).")
                            .foregroundStyle(.secondary)
                            .frame(width: 22, alignment: .leading)
                        TextField("Player \(i + 1)", text: $names[i])
                            .focused($focused, equals: i)
                            .submitLabel(i == names.count - 1 && names.count < maxPlayers ? .next : .done)
                            .onSubmit { addRow(after: i) }
                        if names.count > 2 {
                            Button(role: .destructive) {
                                names.remove(at: i)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
                if names.count < maxPlayers {
                    Button {
                        names.append("")
                        focused = names.count - 1
                    } label: {
                        Label("Add Player", systemImage: "plus.circle.fill")
                    }
                }
            } header: {
                Text("Players")
            } footer: {
                Text("2–6 players. You roll the real dice — this app keeps the score.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppBackground())
        .navigationTitle("New Game")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Start") { store.newGame(playerNames: names) }
                    .fontWeight(.semibold)
                    .disabled(validCount < 2)
            }
        }
    }

    private var brandHeader: some View {
        VStack(spacing: 10) {
            Image(systemName: "dice.fill")
                .font(.system(size: 40))
                .foregroundStyle(Color.accentColor)
                .shadow(color: Color.accentColor.opacity(0.5), radius: 12)
            Text("YatzPad")
                .font(Theme.rounded(38, .heavy))
            Text("Keep score, ditch the paper.")
                .font(Theme.rounded(15, .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    private var validCount: Int {
        names.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count
    }

    private func addRow(after i: Int) {
        guard i == names.count - 1, names.count < maxPlayers else { return }
        names.append("")
        focused = names.count - 1
    }
}
