import SwiftUI

enum LifePlannerTheme {
    static let background = Color(red: 0.027, green: 0.043, blue: 0.094)
    static let surface = Color.white.opacity(0.07)
    static let cyan = Color(red: 0.333, green: 0.902, blue: 1.0)
    static let violet = Color(red: 0.655, green: 0.545, blue: 0.980)
    static let mint = Color(red: 0.350, green: 0.950, blue: 0.720)
    static let amber = Color(red: 1.0, green: 0.720, blue: 0.350)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let gradient = LinearGradient(
        colors: [cyan, violet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension HabitColor {
    var color: Color {
        switch self {
        case .cyan: return LifePlannerTheme.cyan
        case .violet: return LifePlannerTheme.violet
        case .mint: return LifePlannerTheme.mint
        case .amber: return LifePlannerTheme.amber
        }
    }
}

extension TaskPriority {
    var color: Color {
        switch self {
        case .low: return LifePlannerTheme.mint
        case .medium: return LifePlannerTheme.amber
        case .high: return LifePlannerTheme.violet
        }
    }
}
