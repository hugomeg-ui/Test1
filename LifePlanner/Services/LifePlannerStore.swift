import Combine
import Foundation

@MainActor
final class LifePlannerStore: ObservableObject {
    @Published private(set) var state: LifePlannerState

    private let defaults: UserDefaults
    private let storageKey: String

    init(defaults: UserDefaults = .standard, storageKey: String = "lifePlanner.state.v1") {
        self.defaults = defaults
        self.storageKey = storageKey
        self.state = .sample

        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(LifePlannerState.self, from: data) {
            self.state = decoded
        }
    }

    func toggleHabit(_ habitID: UUID, on date: Date = Date()) {
        guard let index = state.habits.firstIndex(where: { $0.id == habitID }) else { return }
        state.habits[index].toggle(for: date)
        persist()
    }

    func addHabit(title: String, symbolName: String, color: HabitColor) {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }
        state.habits.append(Habit(title: cleanedTitle, symbolName: symbolName, color: color))
        persist()
    }

    func deleteHabit(_ habitID: UUID) {
        state.habits.removeAll { $0.id == habitID }
        persist()
    }

    func toggleTask(_ taskID: UUID) {
        guard let index = state.tasks.firstIndex(where: { $0.id == taskID }) else { return }
        state.tasks[index].isCompleted.toggle()
        persist()
    }

    func addTask(title: String, dueDate: Date, priority: TaskPriority) {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }
        state.tasks.append(PlannerTask(title: cleanedTitle, dueDate: dueDate, priority: priority))
        state.tasks.sort { $0.dueDate < $1.dueDate }
        persist()
    }

    func deleteTask(_ taskID: UUID) {
        state.tasks.removeAll { $0.id == taskID }
        persist()
    }

    func addGoal(title: String, detail: String, targetDate: Date, symbolName: String) {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }
        state.goals.append(
            Goal(
                title: cleanedTitle,
                detail: detail.trimmingCharacters(in: .whitespacesAndNewlines),
                targetDate: targetDate,
                symbolName: symbolName
            )
        )
        persist()
    }

    func updateGoalProgress(_ goalID: UUID, progress: Double) {
        guard let index = state.goals.firstIndex(where: { $0.id == goalID }) else { return }
        state.goals[index].progress = min(max(progress, 0), 1)
        persist()
    }

    func deleteGoal(_ goalID: UUID) {
        state.goals.removeAll { $0.id == goalID }
        persist()
    }

    func updateWellbeing(mood: Int? = nil, energy: Double? = nil) {
        if let mood {
            state.wellbeing.mood = min(max(mood, 1), 5)
        }
        if let energy {
            state.wellbeing.energy = min(max(energy, 0), 1)
        }
        state.wellbeing.updatedAt = Date()
        persist()
    }

    func updateUserName(_ userName: String) {
        let cleanedName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        state.userName = cleanedName.isEmpty ? "Explorateur" : cleanedName
        persist()
    }

    func updateVisionStatement(_ statement: String) {
        state.visionStatement = statement
        persist()
    }

    func updateReminder(enabled: Bool, date: Date) {
        state.dailyReminderEnabled = enabled
        state.reminderDate = date
        persist()
    }

    func resetAllData() {
        state = .empty
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
