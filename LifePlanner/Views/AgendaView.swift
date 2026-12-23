import SwiftUI

struct AgendaView: View {
    @EnvironmentObject private var store: LifePlannerStore
    @State private var showTaskEditor = false
    @State private var showCompleted = true

    private struct DaySection: Identifiable {
        let date: Date
        let tasks: [PlannerTask]

        var id: Date { date }
    }

    private var sections: [DaySection] {
        let calendar = Calendar.current
        let filteredTasks = store.state.tasks.filter { showCompleted || !$0.isCompleted }
        let grouped = Dictionary(grouping: filteredTasks) { calendar.startOfDay(for: $0.dueDate) }

        return grouped.map { entry in
            DaySection(
                date: entry.key,
                tasks: entry.value.sorted { first, second in first.dueDate < second.dueDate }
            )
        }
        .sorted { first, second in first.date < second.date }
    }

    var body: some View {
        ZStack {
            NeonBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    filterCard
                    timelineSection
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
                Text("LIGNE TEMPORELLE")
                    .font(.caption.weight(.semibold))
                    .tracking(1.6)
                    .foregroundStyle(LifePlannerTheme.cyan)

                Text("Ton agenda")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(LifePlannerTheme.textPrimary)

                Text("Chaque échéance à sa place.")
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }

            Spacer()

            NeonIconButton(
                systemName: "plus",
                accessibilityLabel: "Ajouter une échéance"
            ) {
                showTaskEditor = true
            }
        }
    }

    private var filterCard: some View {
        GlassCard {
            Toggle("Afficher les tâches terminées", isOn: $showCompleted)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LifePlannerTheme.textPrimary)
                .tint(LifePlannerTheme.cyan)
        }
    }

    private var timelineSection: some View {
        VStack(spacing: 18) {
            if sections.isEmpty {
                GlassCard {
                    EmptyStateView(
                        symbolName: "calendar.badge.plus",
                        title: "Aucune échéance",
                        message: "Ajoute une tâche ou masque les éléments terminés pour voir ta timeline."
                    )
                }
            } else {
                ForEach(sections) { section in
                    VStack(spacing: 12) {
                        SectionHeader(sectionTitle(section.date))

                        GlassCard {
                            VStack(spacing: 16) {
                                ForEach(section.tasks) { task in
                                    TaskRow(task: task) {
                                        store.toggleTask(task.id)
                                    }
                                    .contextMenu {
                                        Button("Supprimer", role: .destructive) {
                                            store.deleteTask(task.id)
                                        }
                                    }

                                    if task.id != section.tasks.last?.id {
                                        Divider()
                                            .background(Color.white.opacity(0.08))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Aujourd’hui" }
        if calendar.isDateInTomorrow(date) { return "Demain" }

        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: date).capitalized
    }
}
