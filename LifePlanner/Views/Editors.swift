import SwiftUI

struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LifePlannerStore

    @State private var title = ""
    @State private var dueDate = Date()
    @State private var priority: TaskPriority = .medium

    var body: some View {
        NavigationStack {
            Form {
                Section("Détails") {
                    TextField("Ex. Préparer la présentation", text: $title)
                }

                Section("Échéance") {
                    DatePicker(
                        "Date et heure",
                        selection: $dueDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    Picker("Priorité", selection: $priority) {
                        ForEach(TaskPriority.allCases) { value in
                            Text(value.title).tag(value)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LifePlannerTheme.background.ignoresSafeArea())
            .navigationTitle("Nouvelle tâche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(LifePlannerTheme.cyan)
    }

    private func save() {
        store.addTask(title: title, dueDate: dueDate, priority: priority)
        dismiss()
    }
}

struct GoalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LifePlannerStore

    @State private var title = ""
    @State private var detail = ""
    @State private var targetDate = Date()
    @State private var symbolName = "star.fill"

    var body: some View {
        NavigationStack {
            Form {
                Section("Objectif") {
                    TextField("Ex. Lancer mon projet", text: $title)

                    TextField("Pourquoi cet objectif compte ?", text: $detail, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Trajectoire") {
                    DatePicker("Date cible", selection: $targetDate, displayedComponents: .date)

                    Picker("Symbole", selection: $symbolName) {
                        ForEach(EditorSymbols.goals, id: \.self) { symbol in
                            Label(EditorSymbols.title(for: symbol), systemImage: symbol).tag(symbol)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LifePlannerTheme.background.ignoresSafeArea())
            .navigationTitle("Nouvel objectif")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(LifePlannerTheme.violet)
    }

    private func save() {
        store.addGoal(
            title: title,
            detail: detail,
            targetDate: targetDate,
            symbolName: symbolName
        )
        dismiss()
    }
}

struct HabitEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LifePlannerStore

    @State private var title = ""
    @State private var symbolName = "sparkles"
    @State private var color: HabitColor = .cyan

    var body: some View {
        NavigationStack {
            Form {
                Section("Rituel") {
                    TextField("Ex. Lire 20 minutes", text: $title)
                }

                Section("Apparence") {
                    Picker("Symbole", selection: $symbolName) {
                        ForEach(EditorSymbols.habits, id: \.self) { symbol in
                            Label(EditorSymbols.title(for: symbol), systemImage: symbol).tag(symbol)
                        }
                    }

                    Picker("Couleur", selection: $color) {
                        ForEach(HabitColor.allCases) { value in
                            HStack {
                                Image(systemName: "circle.fill")
                                    .foregroundStyle(value.color)
                                Text(value.title)
                            }
                            .tag(value)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LifePlannerTheme.background.ignoresSafeArea())
            .navigationTitle("Nouvelle habitude")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(LifePlannerTheme.mint)
    }

    private func save() {
        store.addHabit(title: title, symbolName: symbolName, color: color)
        dismiss()
    }
}

private enum EditorSymbols {
    static let goals = ["star.fill", "rocket.fill", "heart.fill", "airplane", "book.fill", "leaf.fill"]
    static let habits = ["sparkles", "leaf.fill", "book.fill", "figure.run", "moon.fill", "drop.fill"]

    static func title(for symbol: String) -> String {
        switch symbol {
        case "star.fill": return "Étoile"
        case "rocket.fill": return "Fusée"
        case "heart.fill": return "Cœur"
        case "airplane": return "Avion"
        case "book.fill": return "Livre"
        case "leaf.fill": return "Feuille"
        case "sparkles": return "Éclat"
        case "figure.run": return "Mouvement"
        case "moon.fill": return "Lune"
        case "drop.fill": return "Goutte"
        default: return "Symbole"
        }
    }
}
