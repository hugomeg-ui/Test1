import Foundation

struct Habit: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var symbolName: String
    var color: HabitColor
    var completedDates: Set<Date>

    init(
        id: UUID = UUID(),
        title: String,
        symbolName: String = "sparkles",
        color: HabitColor = .cyan,
        completedDates: Set<Date> = []
    ) {
        self.id = id
        self.title = title
        self.symbolName = symbolName
        self.color = color
        self.completedDates = completedDates
    }

    func isCompleted(on date: Date) -> Bool {
        let calendar = Calendar.current
        return completedDates.contains { calendar.isDate($0, inSameDayAs: date) }
    }

    mutating func toggle(for date: Date) {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        if let existing = completedDates.first(where: { calendar.isDate($0, inSameDayAs: day) }) {
            completedDates.remove(existing)
        } else {
            completedDates.insert(day)
        }
    }

    var currentStreak: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var offset = isCompleted(on: today) ? 0 : -1
        var streak = 0

        while offset >= -365 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { break }
            guard isCompleted(on: day) else { break }
            streak += 1
            offset -= 1
        }

        return streak
    }
}

enum HabitColor: String, Codable, CaseIterable, Identifiable {
    case cyan
    case violet
    case mint
    case amber

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cyan: return "Cyan"
        case .violet: return "Violet"
        case .mint: return "Menthe"
        case .amber: return "Ambre"
        }
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var title: String {
        switch self {
        case .low: return "Bas"
        case .medium: return "Moyen"
        case .high: return "Haute"
        }
    }
}

struct PlannerTask: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var dueDate: Date
    var isCompleted: Bool
    var priority: TaskPriority

    init(
        id: UUID = UUID(),
        title: String,
        dueDate: Date = Date(),
        isCompleted: Bool = false,
        priority: TaskPriority = .medium
    ) {
        self.id = id
        self.title = title
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priority = priority
    }
}

struct Goal: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var detail: String
    var progress: Double
    var targetDate: Date
    var symbolName: String

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        progress: Double = 0,
        targetDate: Date = Date(),
        symbolName: String = "star.fill"
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.progress = min(max(progress, 0), 1)
        self.targetDate = targetDate
        self.symbolName = symbolName
    }
}

struct WellbeingEntry: Codable, Equatable {
    var mood: Int
    var energy: Double
    var updatedAt: Date

    init(mood: Int = 3, energy: Double = 0.5, updatedAt: Date = Date()) {
        self.mood = min(max(mood, 1), 5)
        self.energy = min(max(energy, 0), 1)
        self.updatedAt = updatedAt
    }
}

struct LifePlannerState: Codable, Equatable {
    var habits: [Habit]
    var goals: [Goal]
    var tasks: [PlannerTask]
    var wellbeing: WellbeingEntry
    var userName: String
    var visionStatement: String
    var dailyReminderEnabled: Bool
    var reminderDate: Date

    init(
        habits: [Habit] = [],
        goals: [Goal] = [],
        tasks: [PlannerTask] = [],
        wellbeing: WellbeingEntry = WellbeingEntry(),
        userName: String = "Explorateur",
        visionStatement: String = "",
        dailyReminderEnabled: Bool = false,
        reminderDate: Date? = nil
    ) {
        self.habits = habits
        self.goals = goals
        self.tasks = tasks
        self.wellbeing = wellbeing
        self.userName = userName
        self.visionStatement = visionStatement
        self.dailyReminderEnabled = dailyReminderEnabled
        self.reminderDate = reminderDate ?? Self.defaultReminderDate
    }

    static var empty: LifePlannerState {
        LifePlannerState()
    }

    static var sample: LifePlannerState {
        LifePlannerState(
            habits: [
                Habit(
                    title: "Méditer",
                    symbolName: "leaf.fill",
                    color: .mint,
                    completedDates: Self.dates(offsets: [-1, -2, -3, -4])
                ),
                Habit(
                    title: "Lire 20 minutes",
                    symbolName: "book.fill",
                    color: .violet,
                    completedDates: Self.dates(offsets: [-1, -3])
                ),
                Habit(
                    title: "Bouger",
                    symbolName: "figure.run",
                    color: .cyan,
                    completedDates: Self.dates(offsets: [-2, -4])
                ),
                Habit(
                    title: "Déconnexion digitale",
                    symbolName: "moon.fill",
                    color: .amber,
                    completedDates: Self.dates(offsets: [-1])
                )
            ],
            goals: [
                Goal(
                    title: "Lancer mon projet créatif",
                    detail: "Transformer une idée en prototype partageable.",
                    progress: 0.65,
                    targetDate: Self.date(offset: 45),
                    symbolName: "rocket.fill"
                ),
                Goal(
                    title: "Retrouver un rythme durable",
                    detail: "Bouger régulièrement sans chercher la performance.",
                    progress: 0.4,
                    targetDate: Self.date(offset: 30),
                    symbolName: "heart.fill"
                ),
                Goal(
                    title: "Voyager léger",
                    detail: "Préparer une escapade avec moins d’écrans et plus d’espace.",
                    progress: 0.2,
                    targetDate: Self.date(offset: 90),
                    symbolName: "airplane"
                )
            ],
            tasks: [
                PlannerTask(
                    title: "Finaliser la présentation Nova",
                    dueDate: Self.date(offset: 0, hour: 18),
                    priority: .high
                ),
                PlannerTask(
                    title: "Déjeuner sans écran",
                    dueDate: Self.date(offset: 0, hour: 12, minute: 30),
                    isCompleted: true,
                    priority: .low
                ),
                PlannerTask(
                    title: "Session de sport",
                    dueDate: Self.date(offset: 1, hour: 9),
                    priority: .medium
                ),
                PlannerTask(
                    title: "Appeler un proche",
                    dueDate: Self.date(offset: 3, hour: 19),
                    priority: .low
                )
            ],
            wellbeing: WellbeingEntry(mood: 4, energy: 0.72),
            userName: "Explorateur",
            visionStatement: "Construire une vie alignée, avec assez d’espace pour créer, apprendre et profiter de l’instant.",
            reminderDate: Self.defaultReminderDate
        )
    }

    private static var defaultReminderDate: Date {
        Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()
    }

    private static func dates(offsets: [Int]) -> Set<Date> {
        Set(offsets.map { date(offset: $0) }.map { Calendar.current.startOfDay(for: $0) })
    }

    private static func date(offset: Int, hour: Int = 12, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: offset, to: Date()) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }
}
