//
//  HomeDashboardView.swift
//  DF862b
//

import SwiftUI

struct HomeDashboardView: View {
    @ObservedObject var appState: AppStateViewModel
    @StateObject private var homeVM = HomeViewModel()

    var body: some View {
        ZStack {
            SpireBackgroundView(biome: .nebulaVault)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.verticalRhythm) {
                    mainActions
                    difficultySection
                    statsCard
                    secondaryActions
                }
                .padding(Theme.outerPadding)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $homeVM.showRunSetupSheet) {
            runSetupSheet(onConfirm: {
                homeVM.showRunSetupSheet = false
                homeVM.startRun(seed: nil)
                appState.navigate(to: .game(difficulty: homeVM.selectedDifficulty, runSeed: nil))
            })
        }
        .sheet(isPresented: $homeVM.showInfoSheet) {
            howItWorksSheet
        }
    }

    private var mainActions: some View {
        VStack(spacing: 12) {
            if homeVM.canContinue, let run = homeVM.savedRun {
                Button(action: {
                    appState.navigate(to: .game(difficulty: run.difficulty, runSeed: run.runSeed))
                }) {
                    HStack {
                        Text("Continue")
                            .font(.headline)
                        Text("Floor \(run.floorNumber)")
                            .font(.subheadline)
                            .opacity(0.9)
                    }
                    .foregroundColor(Theme.primaryBackground)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.buttonMinHeight)
                    .background(Theme.secondaryAccent)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            Button(action: {
                homeVM.showRunSetupSheet = true
            }) {
                Text(homeVM.canContinue ? "Start New Run" : "Start Run")
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.buttonMinHeight)
                    .background(Theme.surfaceCard)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.surfaceStroke, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }

    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Difficulty")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { d in
                    let isSelected = homeVM.selectedDifficulty == d
                    Button(action: { homeVM.selectedDifficulty = d }) {
                        Text(d.displayName)
                            .font(.caption)
                            .fontWeight(isSelected ? .semibold : .regular)
                            .foregroundColor(isSelected ? Theme.primaryBackground : Theme.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.buttonMinHeight)
                            .background(isSelected ? Theme.primaryAccent : Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(homeVM.selectedDifficulty.description)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
                .padding(.top, 4)
        }
        .padding(Theme.cardPadding)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Theme.surfaceStroke, lineWidth: 1))
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Statistics")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textSecondary)
            gridStats
        }
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Theme.surfaceStroke, lineWidth: 1))
    }

    private var gridStats: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        return LazyVGrid(columns: columns, spacing: 8) {
            statRow("Highest Floor", "\(homeVM.stats.highestFloor)")
            statRow("Floors Cleared", "\(homeVM.stats.totalFloorsCleared)")
            statRow("Best Combo", "\(homeVM.stats.bestCombo)")
            statRow("Aether Shards", "\(homeVM.stats.totalShards)")
            statRow("Starprints", "\(homeVM.stats.totalStarprints)")
        }
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(Theme.textPrimary)
        }
    }

    private var secondaryActions: some View {
        HStack(spacing: 12) {
            Button(action: { homeVM.showInfoSheet = true }) {
                Text("How it works")
                    .font(.subheadline)
                    .foregroundColor(Theme.primaryAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.buttonMinHeight)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            Button(action: { appState.navigate(to: .settings) }) {
                Text("Settings")
                    .font(.subheadline)
                    .foregroundColor(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.buttonMinHeight)
                    .background(Theme.surfaceCard)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.surfaceStroke, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }

    private func runSetupSheet(onConfirm: @escaping () -> Void) -> some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 16) {
                    Text("Difficulty: \(homeVM.selectedDifficulty.displayName)")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    Text("• Enemy speed: \(homeVM.selectedDifficulty.enemySpeedMultiplier, specifier: "%.2f")×")
                    Text("• Projectile speed: \(homeVM.selectedDifficulty.projectileSpeedMultiplier, specifier: "%.2f")×")
                    Text("• Glyph preview: \(homeVM.selectedDifficulty.glyphPreviewTime, specifier: "%.1f")s")
                    Text("• Reward multiplier: \(homeVM.selectedDifficulty.rewardMultiplier, specifier: "%.2f")×")
                    Spacer()
                    Button(action: onConfirm) {
                        Text("Confirm & Start")
                            .font(.headline)
                            .foregroundColor(Theme.primaryBackground)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.buttonMinHeight)
                            .background(Theme.secondaryAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .foregroundColor(Theme.textSecondary)
                .padding(Theme.outerPadding)
            }
            .navigationTitle("Run Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { homeVM.showRunSetupSheet = false }
                        .foregroundColor(Theme.primaryAccent)
                }
            }
        }
    }

    private var howItWorksSheet: some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        sectionTitle("Action stage")
                        Text("Move Lumen left or right across lanes. Your beacon shoots upward. Clear enemies to fill the Floor Integrity bar. Avoid hits to keep your shields. Collect Aether Shards, Starprints, and temporary power-ups (Phase, Overcharge).")
                            .font(.body)
                            .foregroundColor(Theme.textSecondary)
                        sectionTitle("Glyph Sync")
                        Text("After each floor, sync the runes to open the gate: reveal tiles and find matching pairs. Complete in time to proceed without penalty.")
                            .font(.body)
                            .foregroundColor(Theme.textSecondary)
                        sectionTitle("Upgrades")
                        Text("After each successful sync, choose one of three random upgrades to strengthen Lumen for the next floor.")
                            .font(.body)
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(Theme.outerPadding)
                }
            }
            .navigationTitle("How it works")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { homeVM.showInfoSheet = false }
                        .foregroundColor(Theme.primaryAccent)
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundColor(Theme.textPrimary)
    }
}
