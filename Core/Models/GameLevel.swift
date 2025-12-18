import Foundation
import SwiftData

@Model
class GameLevel: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var name: String
    var levelNumber: Int?
    var levelDescription: String
    var objectives: [String]
    var difficulty: DifficultyLevel
    var estimatedPlaytime: TimeInterval? // in minutes
    var environment: String?
    var keyFeatures: [String]
    var createdDate: Date
    var lastModified: Date

    // Relationships
    @Relationship(deleteRule: .cascade)
    var documents: [GameDocument] = []

    @Relationship(deleteRule: .cascade)
    var images: [GameImage] = []

    init(id: UUID = UUID(), name: String, levelNumber: Int? = nil, levelDescription: String, objectives: [String] = [], difficulty: DifficultyLevel = .medium, estimatedPlaytime: TimeInterval? = nil, environment: String? = nil, keyFeatures: [String] = []) {
        self.id = id
        self.name = name
        self.levelNumber = levelNumber
        self.levelDescription = levelDescription
        self.objectives = objectives
        self.difficulty = difficulty
        self.estimatedPlaytime = estimatedPlaytime
        self.environment = environment
        self.keyFeatures = keyFeatures
        self.createdDate = Date()
        self.lastModified = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameLevel, rhs: GameLevel) -> Bool {
        lhs.id == rhs.id
    }
}

enum DifficultyLevel: String, Codable, CaseIterable {
    case veryEasy = "Very Easy"
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    case veryHard = "Very Hard"
    case expert = "Expert"
}