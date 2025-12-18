import SwiftUI
import SwiftData

struct GameImagesView: View {
    @Bindable var game: Game

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("\(game.images.count) Images")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal)

                if game.images.isEmpty {
                    ContentUnavailableView(
                        "No Images",
                        systemImage: "photo.stack.fill",
                        description: Text("Images will appear here")
                    )
                    .padding(.top, 60)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 16) {
                        ForEach(game.images) { image in
                            ImageCard(image: image)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}