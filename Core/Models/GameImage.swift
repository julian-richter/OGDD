import Foundation
import SwiftData

@Model
class GameImage: Identifiable, Hashable {
    @Attribute(.unique) var id: UUID
    var title: String
    var imageData: Data?
    var imageURL: URL?
    var imageType: ImageType
    var createdDate: Date

    // Optional relationship back to parent (will be set by the parent)
    var parentId: UUID?
    var parentType: ImageParentType?

    init(id: UUID = UUID(), title: String, imageData: Data? = nil, imageURL: URL? = nil, imageType: ImageType, parentId: UUID? = nil, parentType: ImageParentType? = nil) {
        self.id = id
        self.title = title
        self.imageData = imageData
        self.imageURL = imageURL
        self.imageType = imageType
        self.parentId = parentId
        self.parentType = parentType
        self.createdDate = Date()
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameImage, rhs: GameImage) -> Bool {
        lhs.id == rhs.id
    }
}

enum ImageType: String, Codable, CaseIterable {
    case logo = "Logo"
    case cover = "Cover"
    case banner = "Banner"
    case conceptArt = "Concept Art"
    case characterArt = "Character Art"
    case environment = "Environment"
    case ui = "UI/UX"
    case screenshot = "Screenshot"
    case promotional = "Promotional"
    case other = "Other"
}

enum ImageParentType: String, Codable {
    case game = "Game"
    case chapter = "Chapter"
    case character = "Character"
    case level = "Level"
}