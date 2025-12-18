import SwiftUI

struct ThemeColors {
    // Light mode colors - Rose theme
    static let background = Color(hue: 0, saturation: 0, brightness: 1) // hsl(0 0% 100%)
    static let foreground = Color(hue: 240/360, saturation: 0.1, brightness: 0.039) // hsl(240 10% 3.9%)
    static let card = Color(hue: 0, saturation: 0, brightness: 1) // hsl(0 0% 100%)
    static let cardForeground = Color(hue: 240/360, saturation: 0.1, brightness: 0.039) // hsl(240 10% 3.9%)
    static let popover = Color(hue: 0, saturation: 0, brightness: 1) // hsl(0 0% 100%)
    static let popoverForeground = Color(hue: 240/360, saturation: 0.1, brightness: 0.039) // hsl(0 0% 100%)
    static let primary = Color(hue: 330/360, saturation: 0.7, brightness: 0.7) // Rose pink: hsl(330 70% 70%)
    static let primaryForeground = Color(hue: 355.7/360, saturation: 1, brightness: 0.973) // hsl(355.7 100% 97.3%)
    static let secondary = Color(hue: 240/360, saturation: 0.048, brightness: 0.959) // hsl(240 4.8% 95.9%)
    static let secondaryForeground = Color(hue: 240/360, saturation: 0.059, brightness: 0.1) // hsl(240 5.9% 10%)
    static let muted = Color(hue: 240/360, saturation: 0.048, brightness: 0.959) // hsl(240 4.8% 95.9%)
    static let mutedForeground = Color(hue: 240/360, saturation: 0.038, brightness: 0.461) // hsl(240 3.8% 46.1%)
    static let accent = Color(hue: 240/360, saturation: 0.048, brightness: 0.959) // hsl(240 4.8% 95.9%)
    static let accentForeground = Color(hue: 240/360, saturation: 0.059, brightness: 0.1) // hsl(240 5.9% 10%)
    static let destructive = Color(hue: 0, saturation: 0.842, brightness: 0.602) // hsl(0 84.2% 60.2%)
    static let destructiveForeground = Color(hue: 0, saturation: 0, brightness: 0.98) // hsl(0 0% 98%)
    static let border = Color(hue: 240/360, saturation: 0.059, brightness: 0.9) // hsl(240 5.9% 90%)
    static let input = Color(hue: 240/360, saturation: 0.059, brightness: 0.9) // hsl(240 5.9% 90%)
    static let ring = Color(hue: 330/360, saturation: 0.7, brightness: 0.7) // Rose pink

    // Dark mode colors - Rose theme
    static let backgroundDark = Color(hue: 20/360, saturation: 0.143, brightness: 0.041) // hsl(20 14.3% 4.1%)
    static let foregroundDark = Color(hue: 0, saturation: 0, brightness: 0.95) // hsl(0 0% 95%)
    static let cardDark = Color(hue: 24/360, saturation: 0.098, brightness: 0.1) // hsl(24 9.8% 10%)
    static let cardForegroundDark = Color(hue: 0, saturation: 0, brightness: 0.95) // hsl(0 0% 95%)
    static let popoverDark = Color(hue: 0, saturation: 0, brightness: 0.09) // hsl(0 0% 9%)
    static let popoverForegroundDark = Color(hue: 0, saturation: 0, brightness: 0.95) // hsl(0 0% 95%)
    static let primaryDark = Color(hue: 330/360, saturation: 0.7, brightness: 0.7) // Rose pink
    static let primaryForegroundDark = Color(hue: 355.7/360, saturation: 1, brightness: 0.973) // hsl(355.7 100% 97.3%)
    static let secondaryDark = Color(hue: 240/360, saturation: 0.037, brightness: 0.159) // hsl(240 3.7% 15.9%)
    static let secondaryForegroundDark = Color(hue: 0, saturation: 0, brightness: 0.98) // hsl(0 0% 98%)
    static let mutedDark = Color(hue: 0, saturation: 0, brightness: 0.15) // hsl(0 0% 15%)
    static let mutedForegroundDark = Color(hue: 240/360, saturation: 0.05, brightness: 0.649) // hsl(240 5% 64.9%)
    static let accentDark = Color(hue: 12/360, saturation: 0.065, brightness: 0.151) // hsl(12 6.5% 15.1%)
    static let accentForegroundDark = Color(hue: 0, saturation: 0, brightness: 0.98) // hsl(0 0% 98%)
    static let destructiveDark = Color(hue: 0, saturation: 0.628, brightness: 0.306) // hsl(0 62.8% 30.6%)
    static let destructiveForegroundDark = Color(hue: 0, saturation: 0.857, brightness: 0.973) // hsl(0 85.7% 97.3%)
    static let borderDark = Color(hue: 240/360, saturation: 0.037, brightness: 0.159) // hsl(240 3.7% 15.9%)
    static let inputDark = Color(hue: 240/360, saturation: 0.037, brightness: 0.159) // hsl(240 3.7% 15.9%)
    static let ringDark = Color(hue: 330/360, saturation: 0.7, brightness: 0.7) // Rose pink

    // Computed properties for dynamic colors based on color scheme
    static func background(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? backgroundDark : background
    }

    static func foreground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? foregroundDark : foreground
    }

    static func card(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? cardDark : card
    }

    static func cardForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? cardForegroundDark : cardForeground
    }

    static func primary(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? primaryDark : primary
    }

    static func primaryForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? primaryForegroundDark : primaryForeground
    }

    static func secondary(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? secondaryDark : secondary
    }

    static func secondaryForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? secondaryForegroundDark : secondaryForeground
    }

    static func muted(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? mutedDark : muted
    }

    static func mutedForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? mutedForegroundDark : mutedForeground
    }

    static func accent(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accentDark : accent
    }

    static func accentForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accentForegroundDark : accentForeground
    }

    static func destructive(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? destructiveDark : destructive
    }

    static func destructiveForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? destructiveForegroundDark : destructiveForeground
    }

    static func border(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? borderDark : border
    }

    static func input(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? inputDark : input
    }

    static func ring(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? ringDark : ring
    }
}
