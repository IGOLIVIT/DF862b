//
//  SettingsStatsView.swift
//  DF862b
//

import SwiftUI

struct SettingsStatsView: View {
    @ObservedObject var appState: AppStateViewModel
    @State private var showResetConfirmation = false

    private var store: PersistenceStore { PersistenceStore.shared }

    var body: some View {
        ZStack {
            Theme.primaryBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("Settings")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    Spacer()
                    Button(action: { appState.goHome() }) {
                        Text("Done")
                            .font(.headline)
                            .foregroundColor(Theme.primaryAccent)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Theme.outerPadding)
                .padding(.vertical, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.verticalRhythm) {
                        statisticsCard
                        resetButton
                    }
                    .padding(Theme.outerPadding)
                }
            }
        }
        .alert("Reset Progress?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                store.resetProgress()
                appState.hasCompletedOnboarding = false
                appState.goHome()
            }
        } message: {
            Text("All statistics, Aether Shards, Starprints, and saved runs will be cleared. This cannot be undone.")
        }
    }

    private var statisticsCard: some View {
        VStack(alignment: .leading, spacing: Theme.cardPadding) {
            Text("Statistics")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textSecondary)
            statRow("Highest Floor", "\(store.gameStats.highestFloor)")
            statRow("Total Runs", "\(store.gameStats.totalRuns)")
            statRow("Total Floors Cleared", "\(store.gameStats.totalFloorsCleared)")
            statRow("Total Aether Shards", "\(store.gameStats.totalShards)")
            statRow("Total Starprints", "\(store.gameStats.totalStarprints)")
            statRow("Best Combo", "\(store.gameStats.bestCombo)")
            statRow("Longest Run Time", formatTime(store.gameStats.longestRunTime))
        }
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Theme.surfaceStroke, lineWidth: 1))
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.body)
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(Theme.textPrimary)
        }
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return "\(m):\(s < 10 ? "0" : "")\(s)"
    }

    private var resetButton: some View {
        Button(action: { showResetConfirmation = true }) {
            Text("Reset Progress")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.buttonMinHeight)
                .background(Theme.danger.opacity(0.3))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.danger, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
