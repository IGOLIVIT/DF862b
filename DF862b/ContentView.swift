//
//  ContentView.swift
//  DF862b
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppStateViewModel()

    private var isRoutePresented: Binding<Bool> {
        Binding(
            get: { appState.presentedRoute != nil },
            set: { if !$0 { appState.presentedRoute = nil } }
        )
    }

    var body: some View {
        rootView
            .fullScreenCover(isPresented: isRoutePresented) {
                if let route = appState.presentedRoute {
                    destinationView(for: route)
                }
            }
    }

    @ViewBuilder
    private var rootView: some View {
        if appState.hasCompletedOnboarding {
            HomeDashboardView(appState: appState)
        } else {
            OnboardingView(onComplete: { appState.completeOnboarding() })
        }
    }

    @ViewBuilder
    private func destinationView(for route: Route) -> some View {
        switch route {
        case .onboarding:
            OnboardingView(onComplete: { appState.completeOnboarding() })
        case .home:
            HomeDashboardView(appState: appState)
        case .game(let difficulty, let runSeed):
            SpirebreakGameView(difficulty: difficulty, runSeed: runSeed, appState: appState)
        case .runSummary(let floorsCleared, let shards, let starprints, let bestCombo, let timeSurvived):
            RunSummaryView(
                floorsCleared: floorsCleared,
                shards: shards,
                starprints: starprints,
                bestCombo: bestCombo,
                timeSurvived: timeSurvived,
                onRunAgain: { appState.replacePath(with: .game(difficulty: .focus, runSeed: nil)) },
                onHome: { appState.goHome() }
            )
        case .settings:
            SettingsStatsView(appState: appState)
        }
    }
}

#Preview {
    ContentView()
}
