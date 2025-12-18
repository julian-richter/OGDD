import Foundation
import SwiftData

@Model
class GameDocument: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var documentType: DocumentType
    var createdDate: Date
    var lastModified: Date

    // Optional relationship back to parent (will be set by the parent)
    var parentId: UUID?
    var parentType: DocumentParentType?

    init(id: UUID = UUID(), title: String, content: String, documentType: DocumentType, parentId: UUID? = nil, parentType: DocumentParentType? = nil) {
        self.id = id
        self.title = title
        self.content = content
        self.documentType = documentType
        self.parentId = parentId
        self.parentType = parentType
        self.createdDate = Date()
        self.lastModified = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameDocument, rhs: GameDocument) -> Bool {
        lhs.id == rhs.id
    }
}

enum DocumentType: String, Codable, CaseIterable {
    case design = "Design Document"
    case technical = "Technical Document"
    case story = "Story Document"
    case character = "Character Document"
    case level = "Level Document"
    case gameplay = "Gameplay Document"
    case marketing = "Marketing Document"
    case notes = "Notes"
    case other = "Other"
}

enum DocumentParentType: String, Codable {
    case game = "Game"
    case chapter = "Chapter"
    case character = "Character"
    case level = "Level"
}