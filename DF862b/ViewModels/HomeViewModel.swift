//
//  HomeViewModel.swift
//  DF862b
//

import SwiftUI
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var selectedDifficulty: Difficulty = .focus
    @Published var showRunSetupSheet: Bool = false
    @Published var showInfoSheet: Bool = false

    private let store = PersistenceStore.shared

    var stats: GameStats { store.gameStats }
    var canContinue: Bool { store.savedRunState != nil }
    var savedRun: SavedRunState? { store.savedRunState }

    func startRun(seed: UInt64?) {
        showRunSetupSheet = false
    }

    func clearSavedRun() {
        store.savedRunState = nil
    }
}
