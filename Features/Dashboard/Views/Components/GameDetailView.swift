import SwiftUI
import SwiftData

struct GameDetailView: View {
    let game: Game

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                // Header Section
                headerSection

                // Visual Assets Section
                if hasVisualAssets {
                    visualAssetsSection
                }

                // Basic Info Section
                basicInfoSection

                // Story Section
                if !game.chapters.isEmpty {
                    storySection
                }

                // Characters Section
                if !game.characters.isEmpty {
                    charactersSection
                }

                // Levels Section
                if !game.levels.isEmpty {
                    levelsSection
                }

                // Documents Section
                if !game.documents.isEmpty {
                    documentsSection
                }

                // Images Section
                if !game.images.isEmpty {
                    imagesSection
                }

                Spacer(minLength: 40)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
        }
        .background(.background)
        .navigationTitle(game.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let bannerImage = bannerImage {
                bannerImageView(bannerImage)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(game.name)
                    .font(.system(size: 36, weight: .bold, design: .rounded))

                if let genre = game.genre {
                    Text(genre.displayName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                if let description = game.gameDescription {
                    Text(description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                        .padding(.top, 4)
                }
            }
        }
    }

    // MARK: - Visual Assets Section
    private var hasVisualAssets: Bool {
        game.logoImageId != nil || game.coverImageId != nil || game.bannerImageId != nil
    }

    private var visualAssetsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Visual Assets", icon: "photo.fill")

            HStack(spacing: 16) {
                if let logoImage = logoImage {
                    AssetCard(image: logoImage, title: "Logo")
                }

                if let coverImage = coverImage {
                    AssetCard(image: coverImage, title: "Cover")
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Game Details", icon: "info.circle.fill")

            VStack(spacing: 12) {
                InfoRow(label: "Engine", value: game.engine.displayName)

                if let genre = game.genre {
                    InfoRow(label: "Genre", value: genre.displayName)
                }

                if !game.targetPlatforms.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Platforms")
                            .font(.subheadline)
                            .fontWeight(.medium)

                        HStack {
                            ForEach(game.targetPlatforms, id: \.self) { platform in
                                Text(platform.displayName)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.blue.opacity(0.1))
                                    .foregroundStyle(.blue)
                                    .clipShape(.capsule)
                            }
                        }
                    }
                }

                if !game.programmingLanguages.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Programming Languages")
                            .font(.subheadline)
                            .fontWeight(.medium)

                        HStack {
                            ForEach(game.programmingLanguages, id: \.self) { language in
                                Text(language)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.green.opacity(0.1))
                                    .foregroundStyle(.green)
                                    .clipShape(.capsule)
                            }
                        }
                    }
                }

                if !game.themes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Themes")
                            .font(.subheadline)
                            .fontWeight(.medium)

                        HStack {
                            ForEach(game.themes, id: \.self) { theme in
                                Text(theme)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.purple.opacity(0.1))
                                    .foregroundStyle(.purple)
                                    .clipShape(.capsule)
                            }
                        }
                    }
                }

                if let artStyle = game.artStyle {
                    InfoRow(label: "Art Style", value: artStyle)
                }

                if !game.gameplayMechanics.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gameplay Mechanics")
                            .font(.subheadline)
                            .fontWeight(.medium)

                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(game.gameplayMechanics, id: \.self) { mechanic in
                                Text("• \(mechanic)")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Story Section
    private var storySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Story Chapters", icon: "book.fill")

            VStack(spacing: 12) {
                ForEach(game.chapters.sorted { $0.chapterNumber < $1.chapterNumber }) { chapter in
                    ChapterCard(chapter: chapter)
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Characters Section
    private var charactersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Characters", icon: "person.2.fill")

            VStack(spacing: 12) {
                ForEach(game.characters) { character in
                    CharacterCard(character: character)
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Levels Section
    private var levelsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Levels", icon: "map.fill")

            VStack(spacing: 12) {
                ForEach(game.levels.sorted { ($0.levelNumber ?? 0) < ($1.levelNumber ?? 0) }) { level in
                    LevelCard(level: level)
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Documents Section
    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Documents", icon: "doc.fill")

            VStack(spacing: 8) {
                ForEach(game.documents) { document in
                    DocumentRow(document: document)
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Images Section
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Images", icon: "photo.stack.fill")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                ForEach(game.images) { image in
                    ImageCard(image: image)
                }
            }
        }
        .padding(20)
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }

    // MARK: - Helper Views
    private func bannerImageView(_ image: GameImage) -> some View {
        ZStack {
            if let imageData = image.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.2))
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.gray)
                    }
            }
        }
    }

    private var logoImage: GameImage? {
        game.images.first { $0.id == game.logoImageId }
    }

    private var coverImage: GameImage? {
        game.images.first { $0.id == game.coverImageId }
    }

    private var bannerImage: GameImage? {
        game.images.first { $0.id == game.bannerImageId }
    }
}

// MARK: - Supporting Views
struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.tint)
            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.body)
        }
    }
}

struct AssetCard: View {
    let image: GameImage
    let title: String

    var body: some View {
        VStack {
            if let imageData = image.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(.rect(cornerRadius: 8))
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .clipShape(.rect(cornerRadius: 8))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.gray)
                    }
            }

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Chapter Card (for GameDetailView)
struct ChapterCard: View {
    let chapter: GameChapter

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Chapter \(chapter.chapterNumber)")
                    .font(.headline)
                Spacer()
                if let duration = chapter.estimatedDuration {
                    Text("\(Int(duration)) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(chapter.title)
                .font(.subheadline)
                .fontWeight(.medium)

            if !chapter.summary.isEmpty {
                Text(chapter.summary)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            if !chapter.keyEvents.isEmpty {
                HStack {
                    ForEach(chapter.keyEvents.prefix(3), id: \.self) { event in
                        Text(event)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.purple.opacity(0.1))
                            .foregroundStyle(.purple)
                            .clipShape(.capsule)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 8))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Document Row (for GameDetailView)
struct DocumentRow: View {
    let document: GameDocument

    var body: some View {
        HStack {
            Image(systemName: "doc.fill")
                .foregroundStyle(.blue)

            VStack(alignment: .leading) {
                Text(document.title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(document.documentType.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(document.lastModified.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Image Card (for GameDetailView)
struct ImageCard: View {
    let image: GameImage

    var body: some View {
        VStack {
            if let imageData = image.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(.rect(cornerRadius: 8))
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.2))
                    .frame(width: 100, height: 100)
                    .clipShape(.rect(cornerRadius: 8))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.gray)
                    }
            }

            Text(image.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Text(image.imageType.rawValue)
                .font(.caption2)
                .foregroundStyle(.secondary.opacity(0.7))
                .lineLimit(1)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Game.self, configurations: config)
    let game = Game(name: "Sample Game", engine: .unity, programmingLanguages: ["C#", "Swift"], description: "A sample game description")

    GameDetailView(game: game)
        .modelContainer(container)
}
