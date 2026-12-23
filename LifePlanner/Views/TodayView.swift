import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: LifePlannerStore
    @State private var showTaskEditor = false

    private var todayTasks: [PlannerTask] {
        let calendar = Calendar.current
        return store.state.tasks
            .filter { calendar.isDate($0.dueDate, inSameDayAs: Date()) }
            .sorted { $0.dueDate < $1.dueDate }
    }

    private var visibleHabits: [Habit] {
        Array(store.state.habits.prefix(4))
    }

    private var balanceScore: Double {
        let completedTasks = todayTasks.filter { $0.isCompleted }.count
        let taskScore = todayTasks.isEmpty ? 0.5 : Double(completedTasks) / Double(todayTasks.count)
        let completedHabits = store.state.habits.filter { $0.isCompleted(on: Date()) }.count
        let habitScore = store.state.habits.isEmpty ? 0.5 : Double(completedHabits) / Double(store.state.habits.count)
        let score = taskScore * 0.35 + habitScore * 0.35 + store.state.wellbeing.energy * 0.3
        return min(max(score, 0), 1)
    }

    private var energyBinding: Binding<Double> {
        Binding(
            get: { store.state.wellbeing.energy },
            set: { store.updateWellbeing(energy: $0) }
        )
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: Date()).capitalized
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Bonjour" }
        if hour < 18 { return "Bel après-midi" }
        return "Bonsoir"
    }

    var body: some View {
        ZStack {
            NeonBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    balanceCard
                    prioritiesSection
                    habitsSection
                    wellbeingSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(isPresented: $showTaskEditor) {
            TaskEditorView()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(dateLabel.uppercased())
                    .font(.caption.weight(.semibold))
                    .tracking(1.6)
                    .foregroundStyle(LifePlannerTheme.cyan)

                Text("\(greeting), \(store.state.userName)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(LifePlannerTheme.textPrimary)

                Text("Ta journée, en orbite.")
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }

            Spacer()

            NeonIconButton(
                systemName: "plus",
                accessibilityLabel: "Ajouter une tâche"
            ) {
                showTaskEditor = true
            }
        }
    }

    private var balanceCard: some View {
        GlassCard {
            HStack(spacing: 20) {
                ZStack {
                    ProgressRing(progress: balanceScore, lineWidth: 11)
                        .frame(width: 132, height: 132)

                    VStack(spacing: 2) {
                        Text("\(Int((balanceScore * 100).rounded())) %")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(LifePlannerTheme.textPrimary)

                        Text("ÉQUILIBRE")
                            .font(.caption2.weight(.semibold))
                            .tracking(1.2)
                            .foregroundStyle(LifePlannerTheme.textSecondary)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Ton élan aujourd’hui")
                        .font(.headline)
                        .foregroundStyle(LifePlannerTheme.textPrimary)

                    Text("Un équilibre entre actions, habitudes et énergie.")
                        .font(.subheadline)
                        .foregroundStyle(LifePlannerTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Label("Données sur cet iPhone", systemImage: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(LifePlannerTheme.mint)
                }
            }
        }
    }

    private var prioritiesSection: some View {
        VStack(spacing: 14) {
            SectionHeader(
                "Priorités du jour",
                subtitle: "\(todayTasks.filter { !$0.isCompleted }.count) à accomplir"
            )

            GlassCard {
                if todayTasks.isEmpty {
                    EmptyStateView(
                        symbolName: "sparkles",
                        title: "Une journée libre",
                        message: "Ajoute une priorité pour donner une direction à ta journée."
                    )
                } else {
                    VStack(spacing: 16) {
                        ForEach(todayTasks) { task in
                            TaskRow(task: task) {
                                store.toggleTask(task.id)
                            }

                            if task.id != todayTasks.last?.id {
                                Divider()
                                    .background(Color.white.opacity(0.08))
                            }
                        }
                    }
                }
            }
        }
    }

    private var habitsSection: some View {
        VStack(spacing: 14) {
            SectionHeader("Rituels", subtitle: "De petits gestes, une vraie trajectoire")

            GlassCard {
                if visibleHabits.isEmpty {
                    EmptyStateView(
                        symbolName: "arrow.triangle.2.circlepath",
                        title: "Crée ton premier rituel",
                        message: "Retrouve l’onglet Habitudes pour commencer."
                    )
                } else {
                    VStack(spacing: 16) {
                        ForEach(visibleHabits) { habit in
                            Button {
                                store.toggleHabit(habit.id)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: habit.symbolName)
                                        .font(.title3)
                                        .foregroundStyle(habit.color.color)
                                        .frame(width: 32)

                                    Text(habit.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(LifePlannerTheme.textPrimary)

                                    Spacer()

                                    Text("\(habit.currentStreak) j")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(LifePlannerTheme.textSecondary)

                                    Image(
                                        systemName: habit.isCompleted(on: Date()) ? "checkmark.circle.fill" : "circle"
                                    )
                                    .font(.title3)
                                    .foregroundStyle(
                                        habit.isCompleted(on: Date()) ? habit.color.color : LifePlannerTheme.textSecondary
                                    )
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var wellbeingSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Check-in énergétique", subtitle: "Comment te sens-tu maintenant ?")

                HStack(spacing: 4) {
                    ForEach(1...5, id: \.self) { value in
                        Button {
                            store.updateWellbeing(mood: value)
                        } label: {
                            Text(moodSymbol(for: value))
                                .font(.title3)
                                .padding(6)
                                .background(
                                    Circle().fill(
                                        value == store.state.wellbeing.mood
                                            ? LifePlannerTheme.cyan.opacity(0.2)
                                            : Color.clear
                                    )
                                )
                                .overlay(
                                    Circle().stroke(
                                        value == store.state.wellbeing.mood
                                            ? LifePlannerTheme.cyan
                                            : Color.clear,
                                        lineWidth: 1
                                    )
                                )
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel("Humeur \(value) sur 5")
                    }
                }

                VStack(spacing: 8) {
                    HStack {
                        Text("Énergie")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(LifePlannerTheme.textPrimary)

                        Spacer()

                        Text("\(Int((store.state.wellbeing.energy * 100).rounded())) %")
                            .font(.subheadline)
                            .foregroundStyle(LifePlannerTheme.violet)
                    }

                    Slider(value: energyBinding, in: 0...1)
                        .tint(LifePlannerTheme.violet)
                }
            }
        }
    }

    private func moodSymbol(for value: Int) -> String {
        switch value {
        case 1: return "😞"
        case 2: return "😕"
        case 3: return "😐"
        case 4: return "🙂"
        default: return "🤩"
        }
    }
}
