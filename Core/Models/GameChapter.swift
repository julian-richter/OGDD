import Foundation
import SwiftData

@Model
class GameChapter: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var title: String
    var summary: String
    var chapterNumber: Int
    var estimatedDuration: TimeInterval? // in minutes
    var keyEvents: [String]
    var createdDate: Date
    var lastModified: Date

    // Relationships
    @Relationship(deleteRule: .cascade)
    var documents: [GameDocument] = []

    @Relationship(deleteRule: .cascade)
    var images: [GameImage] = []

    init(id: UUID = UUID(), title: String, summary: String, chapterNumber: Int, estimatedDuration: TimeInterval? = nil, keyEvents: [String] = []) {
        self.id = id
        self.title = title
        self.summary = summary
        self.chapterNumber = chapterNumber
        self.estimatedDuration = estimatedDuration
        self.keyEvents = keyEvents
        self.createdDate = Date()
        self.lastModified = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameChapter, rhs: GameChapter) -> Bool {
        lhs.id == rhs.id
    }
}