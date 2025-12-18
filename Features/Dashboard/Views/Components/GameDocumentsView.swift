import SwiftUI
import SwiftData

struct GameDocumentsView: View {
    @Bindable var game: Game

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("\(game.documents.count) Documents")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal)

                if game.documents.isEmpty {
                    ContentUnavailableView(
                        "No Documents",
                        systemImage: "doc.fill",
                        description: Text("Documents will appear here")
                    )
                    .padding(.top, 60)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(game.documents) { document in
                            DocumentRow(document: document)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}