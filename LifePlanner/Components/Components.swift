import SwiftUI

struct NeonBackground: View {
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            LifePlannerTheme.background.ignoresSafeArea()

            Circle()
                .fill(LifePlannerTheme.cyan.opacity(0.14))
                .frame(width: 320, height: 320)
                .blur(radius: 100)
                .offset(x: -130, y: isAnimating ? -220 : -260)

            Circle()
                .fill(LifePlannerTheme.violet.opacity(0.16))
                .frame(width: 360, height: 360)
                .blur(radius: 120)
                .offset(x: 150, y: isAnimating ? 250 : 290)

            LinearGradient(
                colors: [Color.white.opacity(0.035), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
        .accessibilityHidden(true)
    }
}

struct GlassCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Material.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.18), Color.white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.22), radius: 20, x: 0, y: 12)
    }
}

struct SectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundStyle(LifePlannerTheme.textPrimary)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyStateView: View {
    let symbolName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbolName)
                .font(.title)
                .foregroundStyle(LifePlannerTheme.gradient)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LifePlannerTheme.textPrimary)

            Text(message)
                .font(.caption)
                .foregroundStyle(LifePlannerTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat

    init(progress: Double, lineWidth: CGFloat = 10) {
        self.progress = progress
        self.lineWidth = lineWidth
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.09), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                .stroke(
                    LifePlannerTheme.gradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: progress)
        }
    }
}

struct NeonIconButton: View {
    let systemName: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.headline.weight(.semibold))
                .foregroundStyle(LifePlannerTheme.cyan)
                .frame(width: 44, height: 44)
                .background(Circle().fill(LifePlannerTheme.cyan.opacity(0.12)))
                .overlay(Circle().stroke(LifePlannerTheme.cyan.opacity(0.28), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

struct TaskRow: View {
    let task: PlannerTask
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? LifePlannerTheme.mint : task.priority.color)

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(
                            task.isCompleted ? LifePlannerTheme.textSecondary : LifePlannerTheme.textPrimary
                        )
                        .strikethrough(task.isCompleted)

                    Text(task.dueDate, format: .dateTime.hour().minute())
                        .font(.caption)
                        .foregroundStyle(LifePlannerTheme.textSecondary)
                }

                Spacer()

                Text(task.priority.title)
                    .font(.caption2.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(task.priority.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(task.priority.color.opacity(0.12)))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            task.isCompleted ? "Marquer \(task.title) comme à faire" : "Marquer \(task.title) comme terminée"
        )
    }
}
