import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: LifePlannerStore
    @EnvironmentObject private var notifications: NotificationManager
    @Environment(\.openURL) private var openURL

    @State private var userName = ""
    @State private var reminderEnabled = false
    @State private var reminderDate = Date()
    @State private var statusMessage: String?
    @State private var isSavingReminder = false
    @State private var showResetConfirmation = false

    var body: some View {
        ZStack {
            NeonBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    profileCard
                    appearanceCard
                    notificationsCard
                    dataCard
                    aboutCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            userName = store.state.userName
            reminderEnabled = store.state.dailyReminderEnabled
            reminderDate = store.state.reminderDate
        }
        .task {
            await notifications.refreshStatus()
        }
        .confirmationDialog(
            "Réinitialiser toutes les données ?",
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Réinitialiser", role: .destructive) {
                store.resetAllData()
                userName = store.state.userName
                reminderEnabled = false
                statusMessage = "Données réinitialisées."
                Task {
                    await notifications.setDailyReminder(enabled: false, at: Date())
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Les tâches, objectifs, habitudes et préférences seront effacés de cet iPhone.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("CONFIGURATION")
                .font(.caption.weight(.semibold))
                .tracking(1.6)
                .foregroundStyle(LifePlannerTheme.violet)

            Text("Tes réglages")
                .font(.title2.weight(.bold))
                .foregroundStyle(LifePlannerTheme.textPrimary)

            Text("Ton espace, tes règles.")
                .font(.subheadline)
                .foregroundStyle(LifePlannerTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var profileCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("Profil", subtitle: "Comment devons-nous te saluer ?")

                TextField("Ton prénom", text: $userName)
                    .textFieldStyle(.roundedBorder)
                    .tint(LifePlannerTheme.cyan)
                    .onSubmit {
                        store.updateUserName(userName)
                        userName = store.state.userName
                    }

                Button("Enregistrer le prénom") {
                    store.updateUserName(userName)
                    userName = store.state.userName
                }
                .buttonStyle(.borderedProminent)
                .tint(LifePlannerTheme.violet)
            }
        }
    }

    private var appearanceCard: some View {
        GlassCard {
            HStack(spacing: 16) {
                HStack(spacing: -8) {
                    Circle()
                        .fill(LifePlannerTheme.cyan)
                        .frame(width: 38, height: 38)

                    Circle()
                        .fill(LifePlannerTheme.violet)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().stroke(LifePlannerTheme.background, lineWidth: 3))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Neon Horizon")
                        .font(.headline)
                        .foregroundStyle(LifePlannerTheme.textPrimary)

                    Text("Sombre · cyan · violet")
                        .font(.subheadline)
                        .foregroundStyle(LifePlannerTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .foregroundStyle(LifePlannerTheme.gradient)
            }
        }
    }

    private var notificationsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(
                    "Rappel quotidien",
                    subtitle: "Une notification pour revenir à tes priorités."
                )

                HStack {
                    Text("Autorisation")
                        .font(.subheadline)
                        .foregroundStyle(LifePlannerTheme.textSecondary)

                    Spacer()

                    Text(authorizationLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(LifePlannerTheme.cyan)
                }

                Toggle("Activer le rappel", isOn: $reminderEnabled)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LifePlannerTheme.textPrimary)
                    .tint(LifePlannerTheme.cyan)

                DatePicker(
                    "Heure du rappel",
                    selection: $reminderDate,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.compact)
                .tint(LifePlannerTheme.violet)

                if let statusMessage {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(LifePlannerTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    Task {
                        await saveReminder()
                    }
                } label: {
                    HStack(spacing: 8) {
                        if isSavingReminder {
                            ProgressView()
                        }
                        Text("Programmer le rappel")
                    }
                }
                .disabled(isSavingReminder)
                .buttonStyle(.borderedProminent)
                .tint(LifePlannerTheme.cyan)

                if notifications.authorizationStatus == .denied {
                    Button("Ouvrir les Réglages iOS") {
                        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                            openURL(settingsURL)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(LifePlannerTheme.amber)
                }
            }
        }
    }

    private var dataCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("Données", subtitle: "Stockage local, sans compte utilisateur.")

                Label(
                    "\(store.state.tasks.count) tâches · \(store.state.goals.count) objectifs · \(store.state.habits.count) habitudes",
                    systemImage: "internaldrive"
                )
                .font(.subheadline)
                .foregroundStyle(LifePlannerTheme.textSecondary)

                Button("Réinitialiser les données", role: .destructive) {
                    showResetConfirmation = true
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var aboutCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Life Planner")
                    .font(.headline)
                    .foregroundStyle(LifePlannerTheme.textPrimary)

                Text("Version 1.0.0")
                    .font(.subheadline)
                    .foregroundStyle(LifePlannerTheme.textSecondary)

                Text("Conçu pour iPhone avec SwiftUI.")
                    .font(.caption)
                    .foregroundStyle(LifePlannerTheme.textSecondary)
            }
        }
    }

    private var authorizationLabel: String {
        switch notifications.authorizationStatus {
        case .notDetermined: return "Pas encore demandée"
        case .denied: return "Refusée"
        case .authorized: return "Autorisée"
        case .provisional: return "Provisoire"
        case .ephemeral: return "Temporaire"
        @unknown default: return "Inconnue"
        }
    }

    @MainActor
    private func saveReminder() async {
        isSavingReminder = true
        defer { isSavingReminder = false }

        let success = await notifications.setDailyReminder(
            enabled: reminderEnabled,
            at: reminderDate
        )

        if success {
            store.updateReminder(enabled: reminderEnabled, date: reminderDate)
            statusMessage = reminderEnabled ? "Rappel programmé." : "Rappel désactivé."
        } else {
            reminderEnabled = store.state.dailyReminderEnabled
            statusMessage = "Active les notifications dans les Réglages iOS pour programmer ce rappel."
        }
    }
}
