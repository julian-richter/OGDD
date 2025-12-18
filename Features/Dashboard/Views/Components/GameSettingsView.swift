import SwiftUI
import SwiftData

struct GameSettingsView: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @State private var showingDeleteConfirmation = false

    var body: some View {
        Form {
            Section("Danger Zone") {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("Delete Game")
                    }
                }
            }

            Section("Metadata") {
                HStack {
                    Text("Created")
                    Spacer()
                    Text(game.createdDate.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Last Modified")
                    Spacer()
                    Text(game.lastModified.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("ID")
                    Spacer()
                    Text(game.id.uuidString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .alert("Delete Game", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteGame()
            }
        } message: {
            Text("Are you sure you want to delete \"\(game.name)\"? This action cannot be undone.")
        }
    }

    private func deleteGame() {
        modelContext.delete(game)
        try? modelContext.save()
    }
}