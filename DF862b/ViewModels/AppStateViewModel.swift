//
//  AppStateViewModel.swift
//  DF862b
//

import SwiftUI
import Combine

@MainActor
final class AppStateViewModel: ObservableObject {
    @Published var presentedRoute: Route?
    @Published var hasCompletedOnboarding: Bool = false

    private let store = PersistenceStore.shared

    init() {
        hasCompletedOnboarding = store.hasCompletedOnboarding
        presentedRoute = nil
    }

    func completeOnboarding() {
        store.hasCompletedOnboarding = true
        hasCompletedOnboarding = true
    }

    func navigate(to route: Route) {
        presentedRoute = route
    }

    func replacePath(with route: Route) {
        presentedRoute = route
    }

    func goHome() {
        presentedRoute = nil
    }

    func pop() {
        presentedRoute = nil
    }

    func popToRoot() {
        presentedRoute = nil
    }
}
