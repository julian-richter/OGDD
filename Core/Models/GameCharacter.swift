import Foundation
import SwiftData

@Model
class GameCharacter: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var name: String
    var characterType: CharacterType
    var characterDescription: String
    var age: Int?
    var background: String?
    var personality: String?
    var abilities: [String]
    var relationships: [CharacterRelationship]
    var createdDate: Date
    var lastModified: Date

    // Relationships
    @Relationship(deleteRule: .cascade)
    var documents: [GameDocument] = []

    @Relationship(deleteRule: .cascade)
    var images: [GameImage] = []

    init(id: UUID = UUID(), name: String, characterType: CharacterType, characterDescription: String, age: Int? = nil, background: String? = nil, personality: String? = nil, abilities: [String] = [], relationships: [CharacterRelationship] = []) {
        self.id = id
        self.name = name
        self.characterType = characterType
        self.characterDescription = characterDescription
        self.age = age
        self.background = background
        self.personality = personality
        self.abilities = abilities
        self.relationships = relationships
        self.createdDate = Date()
        self.lastModified = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameCharacter, rhs: GameCharacter) -> Bool {
        lhs.id == rhs.id
    }
}

enum CharacterType: String, Codable, CaseIterable {
    case protagonist = "Protagonist"
    case antagonist = "Antagonist"
    case ally = "Ally"
    case npc = "NPC"
    case boss = "Boss"
    case companion = "Companion"
    case other = "Other"
}

struct CharacterRelationship: Codable, Hashable {
    var targetCharacterId: UUID
    var relationshipType: RelationshipType
    var description: String

    enum RelationshipType: String, Codable, CaseIterable {
        case friend = "Friend"
        case enemy = "Enemy"
        case family = "Family"
        case mentor = "Mentor"
        case student = "Student"
        case lover = "Lover"
        case rival = "Rival"
        case ally = "Ally"
        case subordinate = "Subordinate"
        case other = "Other"
    }
}