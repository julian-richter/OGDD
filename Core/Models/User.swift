import Foundation
import SwiftData

@Model
class User {
    @Attribute(.unique) var id: UUID
    var firstName: String

    init(id: UUID = UUID(), firstName: String) {
        self.id = id
        self.firstName = firstName
    }
}
