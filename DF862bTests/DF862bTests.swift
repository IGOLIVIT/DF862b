//
//  DF862bTests.swift
//  DF862bTests
//

import Foundation
import Testing
@testable import DF862b

@MainActor
struct DF862bTests {

    @Test func upgradeApplicationChangesStats() async throws {
        var stats = PlayerStats()
        let def = UpgradeDefinition.all.first(where: { $0.id == "prism_output" })!
        #expect(stats.fireRateMultiplier == 1.0)
        def.apply(&stats)
        #expect(stats.fireRateMultiplier == 1.1)
    }

    @Test func auricPlatingIncreasesMaxShields() async throws {
        var stats = PlayerStats()
        let def = UpgradeDefinition.all.first(where: { $0.id == "auric_plating" })!
        #expect(stats.maxShields == 3)
        def.apply(&stats)
        #expect(stats.maxShields == 4)
    }

    @Test func deterministicRNGSameSeedSameUpgrades() async throws {
        let difficulty = Difficulty.focus
        let seed: UInt64 = 12345
        let vm1 = GameViewModel(difficulty: difficulty, seed: seed)
        let vm2 = GameViewModel(difficulty: difficulty, seed: seed)
        let upgrades1 = vm1.randomUpgrades(count: 3)
        let upgrades2 = vm2.randomUpgrades(count: 3)
        #expect(upgrades1.map(\.id) == upgrades2.map(\.id))
    }

    @Test func persistenceEncodeDecodeStats() async throws {
        var stats = GameStats()
        stats.highestFloor = 5
        stats.totalRuns = 10
        stats.totalFloorsCleared = 42
        let data = try JSONEncoder().encode(stats)
        let decoded = try JSONDecoder().decode(GameStats.self, from: data)
        #expect(decoded.highestFloor == 5)
        #expect(decoded.totalRuns == 10)
        #expect(decoded.totalFloorsCleared == 42)
    }

    @Test func persistenceEncodeDecodeSavedRun() async throws {
        let run = SavedRunState(
            floorNumber: 3,
            difficulty: .focus,
            runSeed: 999,
            upgradesChosen: ["prism_output"],
            shardsEarnedThisRun: 5,
            starprintsEarnedThisRun: 2,
            lastPlayedAt: Date()
        )
        let data = try JSONEncoder().encode(run)
        let decoded = try JSONDecoder().decode(SavedRunState.self, from: data)
        #expect(decoded.floorNumber == 3)
        #expect(decoded.runSeed == 999)
        #expect(decoded.upgradesChosen == ["prism_output"])
    }

    @Test func glyphSyncGeneratesCorrectPairs() async throws {
        let hack = HackViewModel(floor: 1, difficulty: .focus)
        #expect(hack.tiles.count == 6)
        let runeCounts = Dictionary(grouping: hack.tiles, by: { $0.runeIndex }).mapValues(\.count)
        for count in runeCounts.values {
            #expect(count == 2)
        }
    }

    @Test func glyphSyncEightTilesOnHigherFloor() async throws {
        let hack = HackViewModel(floor: 5, difficulty: .focus)
        #expect(hack.tiles.count == 8)
        let runeCounts = Dictionary(grouping: hack.tiles, by: { $0.runeIndex }).mapValues(\.count)
        for count in runeCounts.values {
            #expect(count == 2)
        }
    }
}
