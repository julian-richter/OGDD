import Foundation
import SwiftData

@Model
class Game: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var name: String
    var engine: Engine
    var programmingLanguages: [String]
    var gameDescription: String?

    // Visual Assets
    var logoImageId: UUID?
    var coverImageId: UUID?
    var bannerImageId: UUID?

    // Game Properties
    var genre: Genre?
    var targetPlatforms: [Platform]
    var themes: [String]
    var artStyle: String?
    var gameplayMechanics: [String]

    // Story and Content
    @Relationship(deleteRule: .cascade)
    var chapters: [GameChapter] = []

    @Relationship(deleteRule: .cascade)
    var characters: [GameCharacter] = []

    @Relationship(deleteRule: .cascade)
    var levels: [GameLevel] = []

    // Documents and Images
    @Relationship(deleteRule: .cascade)
    var documents: [GameDocument] = []

    @Relationship(deleteRule: .cascade)
    var images: [GameImage] = []

    // Metadata
    var createdDate: Date
    var lastModified: Date

    init(id: UUID = UUID(), name: String, engine: Engine, programmingLanguages: [String] = [], description: String? = nil, genre: Genre? = nil, targetPlatforms: [Platform] = [], themes: [String] = [], artStyle: String? = nil, gameplayMechanics: [String] = []) {
        self.id = id
        self.name = name
        self.engine = engine
        self.programmingLanguages = programmingLanguages
        self.gameDescription = description
        self.genre = genre
        self.targetPlatforms = targetPlatforms
        self.themes = themes
        self.artStyle = artStyle
        self.gameplayMechanics = gameplayMechanics
        self.createdDate = Date()
        self.lastModified = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    // Equatable conformance (required for Hashable)
    static func == (lhs: Game, rhs: Game) -> Bool {
        lhs.id == rhs.id
    }
}
