//
//  PersistenceStore.swift
//  DF862b
//

import Foundation

final class PersistenceStore {
    static let shared = PersistenceStore()

    private let fileManager = FileManager.default
    private let statsKey = "gameStats"
    private let shardsKey = "aetherShards"
    private let starprintsKey = "starprints"
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    private let savedRunKey = "savedRunState"

    var gameStats: GameStats {
        get { loadStats() }
        set { saveStats(newValue) }
    }

    var aetherShards: Int {
        get { UserDefaults.standard.integer(forKey: shardsKey) }
        set { UserDefaults.standard.set(newValue, forKey: shardsKey) }
    }

    var starprints: Int {
        get { UserDefaults.standard.integer(forKey: starprintsKey) }
        set { UserDefaults.standard.set(newValue, forKey: starprintsKey) }
    }

    var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: hasCompletedOnboardingKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasCompletedOnboardingKey) }
    }

    var savedRunState: SavedRunState? {
        get { loadSavedRun() }
        set { saveSavedRun(newValue) }
    }

    private init() {}

    private func appSupportURL() -> URL {
        guard let url = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            fatalError("Application Support directory not found")
        }
        let dir = url.appendingPathComponent("DF862b", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func statsFileURL() -> URL {
        appSupportURL().appendingPathComponent("stats.json", isDirectory: false)
    }

    private func savedRunFileURL() -> URL {
        appSupportURL().appendingPathComponent("saved_run.json", isDirectory: false)
    }

    private func loadStats() -> GameStats {
        let url = statsFileURL()
        guard fileManager.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else { return GameStats() }
        do {
            return try JSONDecoder().decode(GameStats.self, from: data)
        } catch {
            return GameStats()
        }
    }

    private func saveStats(_ stats: GameStats) {
        let url = statsFileURL()
        do {
            let data = try JSONEncoder().encode(stats)
            try data.write(to: url)
        } catch {}
    }

    private func loadSavedRun() -> SavedRunState? {
        let url = savedRunFileURL()
        guard fileManager.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try JSONDecoder().decode(SavedRunState.self, from: data)
        } catch {
            return nil
        }
    }

    private func saveSavedRun(_ run: SavedRunState?) {
        let url = savedRunFileURL()
        if let run = run {
            do {
                let data = try JSONEncoder().encode(run)
                try data.write(to: url)
            } catch {}
        } else {
            try? fileManager.removeItem(at: url)
        }
    }

    func resetProgress() {
        gameStats = GameStats()
        aetherShards = 0
        starprints = 0
        savedRunState = nil
        UserDefaults.standard.removeObject(forKey: hasCompletedOnboardingKey)
    }
}
