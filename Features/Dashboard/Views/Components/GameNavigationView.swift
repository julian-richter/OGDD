import SwiftUI
import SwiftData

enum GameSection: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case characters = "Characters"
    case levels = "Levels"
    case chapters = "Chapters"
    case documents = "Documents"
    case images = "Images"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .overview: return "info.circle.fill"
        case .characters: return "person.2.fill"
        case .levels: return "map.fill"
        case .chapters: return "book.fill"
        case .documents: return "doc.fill"
        case .images: return "photo.stack.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// Content view that displays the selected section
struct GameSectionContentView: View {
    @Bindable var game: Game
    let section: GameSection
    @Environment(\.modelContext) var modelContext

    var body: some View {
        Group {
            switch section {
            case .overview:
                GameOverviewView(game: game)
            case .characters:
                GameCharactersView(game: game)
            case .levels:
                GameLevelsView(game: game)
            case .chapters:
                GameChaptersView(game: game)
            case .documents:
                GameDocumentsView(game: game)
            case .images:
                GameImagesView(game: game)
            case .settings:
                GameSettingsView(game: game)
            }
        }
        .navigationTitle(section.rawValue)
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Game.self, configurations: config)
    let game = Game(name: "Sample Game", engine: .unity, programmingLanguages: ["C#", "Swift"])

    GameSectionContentView(game: game, section: .overview)
        .modelContainer(container)
}