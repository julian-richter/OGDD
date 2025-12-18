import Foundation

enum Genre: String, Codable, CaseIterable {
    case action = "Action"
    case adventure = "Adventure"
    case rpg = "RPG"
    case strategy = "Strategy"
    case simulation = "Simulation"
    case puzzle = "Puzzle"
    case platformer = "Platformer"
    case shooter = "Shooter"
    case racing = "Racing"
    case sports = "Sports"
    case horror = "Horror"
    case fighting = "Fighting"
    case sandbox = "Sandbox"
    case survival = "Survival"
    case metroidvania = "Metroidvania"
    case battleRoyale = "Battle Royale"
    case mmorpg = "MMORPG"
    case visualNovel = "Visual Novel"
    case idle = "Idle"
    case other = "Other"

    var displayName: String {
        rawValue
    }
}