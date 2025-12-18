import Foundation

enum Engine: String, Codable, CaseIterable {
    case unrealEngine = "Unreal Engine"
    case godot = "Godot"
    case unity = "Unity"

    var displayName: String {
        rawValue
    }
}
