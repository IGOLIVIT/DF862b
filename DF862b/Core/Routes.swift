//
//  Routes.swift
//  DF862b
//

import Foundation

enum Route: Hashable {
    case onboarding
    case home
    case game(difficulty: Difficulty, runSeed: UInt64?)
    case runSummary(floorsCleared: Int, shards: Int, starprints: Int, bestCombo: Int, timeSurvived: TimeInterval)
    case settings
}
