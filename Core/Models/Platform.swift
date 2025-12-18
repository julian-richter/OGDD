import Foundation

enum Platform: String, Codable, CaseIterable {
    case ios = "iOS"
    case ipadOs = "iPadOS"
    case macOS = "macOS"
    case tvOS = "tvOS"
    case watchOS = "watchOS"
    case windows = "Windows"
    case linux = "Linux"
    case android = "Android"
    case playstation4 = "PlayStation 4"
    case playstation5 = "PlayStation 5"
    case xboxOne = "Xbox One"
    case xboxSeriesX = "Xbox Series X/S"
    case nintendoSwitch = "Nintendo Switch"
    case web = "Web"
    case steam = "Steam"
    case epicGames = "Epic Games"
    case other = "Other"

    var displayName: String {
        rawValue
    }
}