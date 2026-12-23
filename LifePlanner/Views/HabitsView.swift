import SwiftUI

struct HabitsView: View {
    @EnvironmentObject private var store: LifePlannerStore
    @State private var showHabitEditor = false

    private var completedToday: Int {
        store.state.habits.filter { $0.isCompleted(on: Date()) }.count
    }

    private var completionScore: Double {
        guard !store.state.habits.isEmpty else { return 0 }
        return Double(completedToday) / Double(store.state.habits.count)
    }

    private var weekDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let start = calendar.date(byAdding: .day, value: -6, to: today) else { return [today] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        ZStack {
            NeonBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    summaryCard
                    habitsSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(isPresented: $showHabitEditor) {
            HabitEditorView()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("SYSTÈME PERSONNEL")
                    .font(.caption.weight(.semibold))
                    .tracking(1.6)
                    .foregroundStyle(LifePlannerTheme.mint)

                Text("Tes rituels")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(LifePlannerTheme.textPrimary)

                Text("La régularité avant l’intensité.")
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }

            Spacer()

            NeonIconButton(
                systemName: "plus",
                accessibilityLabel: "Ajouter une habitude"
            ) {
                showHabitEditor = true
            }
        }
    }

    private var summaryCard: some View {
        GlassCard {
            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(progress: completionScore, lineWidth: 8)
                        .frame(width: 76, height: 76)

                    Text("\(Int((completionScore * 100).rounded())) %")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(LifePlannerTheme.textPrimary)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("\(completedToday) sur \(store.state.habits.count) aujourd’hui")
                        .font(.headline)
                        .foregroundStyle(LifePlannerTheme.textPrimary)

                    Text("Touche un jour pour ajuster les sept derniers jours.")
                        .font(.subheadline)
                        .foregroundStyle(LifePlannerTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var habitsSection: some View {
        VStack(spacing: 14) {
            SectionHeader("Les sept derniers jours", subtitle: "Ta constellation d’habitudes")

            if store.state.habits.isEmpty {
                GlassCard {
                    EmptyStateView(
                        symbolName: "arrow.triangle.2.circlepath",
                        title: "Aucun rituel pour le moment",
                        message: "Ajoute une habitude simple et réversible."
                    )
                }
            } else {
                ForEach(store.state.habits) { habit in
                    GlassCard {
                        VStack(spacing: 18) {
                            Button {
                                store.toggleHabit(habit.id)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: habit.symbolName)
                                        .font(.title2)
                                        .foregroundStyle(habit.color.color)
                                        .frame(width: 36)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(habit.title)
                                            .font(.headline)
                                            .foregroundStyle(LifePlannerTheme.textPrimary)

                                        Text("\(habit.currentStreak) jour(s) d’affilée")
                                            .font(.caption)
                                            .foregroundStyle(LifePlannerTheme.textSecondary)
                                    }

                                    Spacer()

                                    Image(
                                        systemName: habit.isCompleted(on: Date()) ? "checkmark.circle.fill" : "circle"
                                    )
                                    .font(.title2)
                                    .foregroundStyle(
                                        habit.isCompleted(on: Date()) ? habit.color.color : LifePlannerTheme.textSecondary
                                    )
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            HStack(spacing: 6) {
                                ForEach(weekDays, id: \.self) { day in
                                    WeekDayCell(
                                        date: day,
                                        isCompleted: habit.isCompleted(on: day),
                                        accent: habit.color.color
                                    ) {
                                        store.toggleHabit(habit.id, on: day)
                                    }
                                }
                            }
                        }
                    }
                    .contextMenu {
                        Button("Supprimer", role: .destructive) {
                            store.deleteHabit(habit.id)
                        }
                    }
                }
            }
        }
    }
}

private struct WeekDayCell: View {
    let date: Date
    let isCompleted: Bool
    let accent: Color
    let onTap: () -> Void

    private var weekdayLabel: String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = "EEEEE"
        return formatter.string(from: date)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 7) {
                Text(weekdayLabel)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(LifePlannerTheme.textSecondary)

                ZStack {
                    Circle()
                        .fill(isCompleted ? accent.opacity(0.18) : Color.white.opacity(0.05))
                        .frame(width: 32, height: 32)

                    Image(systemName: isCompleted ? "checkmark" : "circle")
                        .font(.caption)
                        .foregroundStyle(isCompleted ? accent : LifePlannerTheme.textSecondary)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityLabel("\(weekdayLabel), \(isCompleted ? "fait" : "à faire")")
    }
}
