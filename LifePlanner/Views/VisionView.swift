import SwiftUI

struct VisionView: View {
    @EnvironmentObject private var store: LifePlannerStore
    @State private var showGoalEditor = false

    private var visionBinding: Binding<String> {
        Binding(
            get: { store.state.visionStatement },
            set: { store.updateVisionStatement($0) }
        )
    }

    var body: some View {
        ZStack {
            NeonBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    visionCard
                    goalsSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(isPresented: $showGoalEditor) {
            GoalEditorView()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("VISION À LONG TERME")
                    .font(.caption.weight(.semibold))
                    .tracking(1.6)
                    .foregroundStyle(LifePlannerTheme.violet)

                Text("Ta constellation")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(LifePlannerTheme.textPrimary)

                Text("Des caps, pas une course.")
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }

            Spacer()

            NeonIconButton(
                systemName: "plus",
                accessibilityLabel: "Ajouter un objectif"
            ) {
                showGoalEditor = true
            }
        }
    }

    private var visionCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Label("Ton intention", systemImage: "quote.opening")
                    .font(.headline)
                    .foregroundStyle(LifePlannerTheme.cyan)

                TextField(
                    "Écris l’intention qui te guide...",
                    text: visionBinding,
                    axis: .vertical
                )
                .lineLimit(3...6)
                .font(.body)
                .foregroundStyle(LifePlannerTheme.textPrimary)
                .tint(LifePlannerTheme.cyan)
            }
        }
    }

    private var goalsSection: some View {
        VStack(spacing: 14) {
            SectionHeader("Objectifs lumineux", subtitle: "Ajuste leur progression à ton rythme")

            if store.state.goals.isEmpty {
                GlassCard {
                    EmptyStateView(
                        symbolName: "orbit",
                        title: "Ta constellation est vide",
                        message: "Ajoute un objectif pour tracer ta prochaine trajectoire."
                    )
                }
            } else {
                ForEach(store.state.goals) { goal in
                    GlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(spacing: 16) {
                                ZStack {
                                    ProgressRing(progress: goal.progress, lineWidth: 7)
                                        .frame(width: 64, height: 64)

                                    Image(systemName: goal.symbolName)
                                        .font(.headline)
                                        .foregroundStyle(LifePlannerTheme.gradient)
                                }

                                VStack(alignment: .leading, spacing: 6) {
                                    Text(goal.title)
                                        .font(.headline)
                                        .foregroundStyle(LifePlannerTheme.textPrimary)

                                    Text(goal.detail)
                                        .font(.subheadline)
                                        .foregroundStyle(LifePlannerTheme.textSecondary)
                                        .lineLimit(3)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }

                            HStack {
                                Text("Progression")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(LifePlannerTheme.textSecondary)

                                Spacer()

                                Text("\(Int((goal.progress * 100).rounded())) %")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(LifePlannerTheme.cyan)
                            }

                            Slider(value: progressBinding(for: goal.id), in: 0...1)
                                .tint(LifePlannerTheme.violet)

                            Label("Cap : \(dateLabel(goal.targetDate))", systemImage: "flag.fill")
                                .font(.caption)
                                .foregroundStyle(LifePlannerTheme.textSecondary)
                        }
                    }
                    .contextMenu {
                        Button("Supprimer", role: .destructive) {
                            store.deleteGoal(goal.id)
                        }
                    }
                }
            }
        }
    }

    private func progressBinding(for goalID: UUID) -> Binding<Double> {
        Binding(
            get: {
                store.state.goals.first(where: { $0.id == goalID })?.progress ?? 0
            },
            set: { store.updateGoalProgress(goalID, progress: $0) }
        )
    }

    private func dateLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }
}
