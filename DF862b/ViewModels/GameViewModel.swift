//
//  GameViewModel.swift
//  DF862b
//

import SwiftUI
import Combine

@MainActor
final class GameViewModel: ObservableObject {
    @Published var currentLane: Int = 1
    @Published var enemies: [Enemy] = []
    @Published var pickups: [Pickup] = []
    @Published var projectiles: [Projectile] = []
    @Published var floorIntegrity: Double = 0
    @Published var shields: Int = 3
    @Published var combo: Int = 0
    @Published var comboMultiplier: Double = 1.0
    @Published var phaseActive: Bool = false
    @Published var overchargeActive: Bool = false
    @Published var isActionComplete: Bool = false
    @Published var didFailAction: Bool = false
    @Published var shardsEarnedThisRun: Int = 0
    @Published var starprintsEarnedThisRun: Int = 0
    @Published var currentFloor: Int = 1
    @Published var runSeed: UInt64 = 0
    @Published var chosenUpgradeIds: [String] = []
    @Published var timeInRun: TimeInterval = 0
    @Published var lastShotTime: TimeInterval = 0
    @Published var isPaused: Bool = false

    let difficulty: Difficulty
    var playerStats: PlayerStats = PlayerStats()
    var maxShields: Int { min(5, playerStats.maxShields) }

    private var rng: SeededRandomNumberGenerator
    private var timer: AnyCancellable?
    private let integrityPerEnemy: Double = 8
    private let integrityPerSecond: Double = 2
    private let baseFireInterval: TimeInterval = 0.45
    private var lastSpawnTime: TimeInterval = 0
    private let spawnInterval: TimeInterval = 1.2
    private var lastComboDecay: TimeInterval = 0
    private let comboDecayInterval: TimeInterval = 2.0
    private var phaseEndAtGameTime: TimeInterval = 0
    private var overchargeEndAtGameTime: TimeInterval = 0
    private let laneCount = 3
    private var gameBounds: CGRect = .zero
    private let projectileSpeed: CGFloat = 420

    init(difficulty: Difficulty, seed: UInt64? = nil) {
        self.difficulty = difficulty
        let initialSeed = seed ?? UInt64.random(in: 0..<UInt64.max)
        self.runSeed = initialSeed
        self.rng = SeededRandomNumberGenerator(seed: initialSeed)
    }

    func setBounds(_ bounds: CGRect) {
        gameBounds = bounds
    }

    func restoreFromSavedRun(_ run: SavedRunState) {
        currentFloor = run.floorNumber
        chosenUpgradeIds = run.upgradesChosen
        shardsEarnedThisRun = run.shardsEarnedThisRun
        starprintsEarnedThisRun = run.starprintsEarnedThisRun
        for id in run.upgradesChosen {
            if let def = UpgradeDefinition.all.first(where: { $0.id == id }) {
                def.apply(&playerStats)
            }
        }
        shields = maxShields
    }

    func startRun() {
        floorIntegrity = 0
        shields = maxShields
        combo = 0
        comboMultiplier = 1.0
        phaseActive = false
        overchargeActive = false
        isActionComplete = false
        didFailAction = false
        currentFloor = 1
        chosenUpgradeIds = []
        timeInRun = 0
        lastShotTime = 0
        lastSpawnTime = 0
        lastComboDecay = 0
        enemies = []
        pickups = []
        projectiles = []
        startGameLoop()
    }

    func startFloor() {
        floorIntegrity = 0
        phaseActive = false
        overchargeActive = false
        isActionComplete = false
        didFailAction = false
        enemies = []
        pickups = []
        projectiles = []
        if currentFloor > 1 && playerStats.shieldRegenEveryFloors != nil {
            let every = playerStats.shieldRegenEveryFloors!
            if currentFloor % every == 0 && shields < maxShields {
                shields = min(maxShields, shields + 1)
            }
        }
        startGameLoop()
    }

    private func startGameLoop() {
        timer = Timer.publish(every: 1.0/60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.tick()
                }
            }
    }

    func stopGameLoop() {
        timer?.cancel()
        timer = nil
    }

    func pause() {
        isPaused = true
        stopGameLoop()
    }

    func resume() {
        isPaused = false
        startGameLoop()
    }

    private func tick() {
        guard !isPaused, !isActionComplete, !didFailAction else { return }
        timeInRun += 1.0/60.0

        if timeInRun - lastComboDecay >= comboDecayInterval {
            lastComboDecay = timeInRun
            if combo > 0 {
                combo = max(0, combo - 1)
                comboMultiplier = 1.0 + Double(combo) * 0.05
            }
        }

        if phaseActive && timeInRun >= phaseEndAtGameTime {
            phaseActive = false
        }
        if overchargeActive && timeInRun >= overchargeEndAtGameTime {
            overchargeActive = false
        }

        floorIntegrity += integrityPerSecond / 60.0
        if floorIntegrity >= 100 {
            floorIntegrity = 100
            isActionComplete = true
            stopGameLoop()
            return
        }

        if timeInRun - lastSpawnTime >= spawnInterval / difficulty.enemySpeedMultiplier {
            lastSpawnTime = timeInRun
            spawnEnemy()
            if Int.random(in: 0..<5, using: &rng) == 0 {
                spawnPickup()
            }
        }

        var toRemove: [UUID] = []
        for i in enemies.indices {
            enemies[i].position.y += CGFloat(80 * difficulty.enemySpeedMultiplier) / 60.0
            if enemies[i].position.y > gameBounds.maxY + 50 {
                toRemove.append(enemies[i].id)
            }
        }
        enemies.removeAll { toRemove.contains($0.id) }

        for i in pickups.indices {
            pickups[i].position.y += CGFloat(60) / 60.0
            if pickups[i].position.y > gameBounds.maxY + 30 {
                toRemove.append(pickups[i].id)
            }
        }
        pickups.removeAll { toRemove.contains($0.id) }

        let fireInterval = baseFireInterval / (playerStats.fireRateMultiplier * (overchargeActive ? 1.5 : 1.0))
        if timeInRun - lastShotTime >= fireInterval {
            lastShotTime = timeInRun
            spawnProjectile()
        }

        let speedMult = CGFloat(difficulty.projectileSpeedMultiplier * playerStats.projectileSpeedMultiplier)
        for i in projectiles.indices {
            projectiles[i].position.y -= (projectileSpeed * speedMult) / 60.0
        }
        projectiles.removeAll { $0.position.y < gameBounds.minY - 20 }

        var projectilesToRemove: Set<UUID> = []
        var enemiesToRemove: Set<UUID> = []
        for p in projectiles where !projectilesToRemove.contains(p.id) {
            for enemy in enemies where !enemiesToRemove.contains(enemy.id) {
                let eRect = CGRect(x: enemy.position.x - 18, y: enemy.position.y - 18, width: 36, height: 36)
                let pRect = CGRect(x: p.position.x - 4, y: p.position.y - 8, width: 8, height: 16)
                if eRect.intersects(pRect) {
                    projectilesToRemove.insert(p.id)
                    enemiesToRemove.insert(enemy.id)
                    floorIntegrity = min(100, floorIntegrity + integrityPerEnemy)
                    combo += 1
                    comboMultiplier = 1.0 + Double(combo) * 0.05
                    break
                }
            }
        }
        enemies.removeAll { enemiesToRemove.contains($0.id) }
        projectiles.removeAll { projectilesToRemove.contains($0.id) }

        guard gameBounds.width >= 50 else { return }
        let lumenFrame = lumenFrameInBounds()
        checkCollisions(lumenFrame: lumenFrame)
    }

    private func lumenFrameInBounds() -> CGRect {
        let laneWidth = gameBounds.width / CGFloat(laneCount)
        let x = gameBounds.minX + laneWidth * (CGFloat(currentLane) + 0.5) - 22
        let y = gameBounds.maxY - 70 - 22
        return CGRect(x: x, y: y, width: 44, height: 44)
    }

    private func spawnEnemy() {
        let lane = Int.random(in: 0..<laneCount, using: &rng)
        let type = SentinelType.allCases.randomElement(using: &rng) ?? .triangle
        let x = gameBounds.minX + gameBounds.width * (CGFloat(lane) + 0.5) / CGFloat(laneCount)
        let speed = CGFloat(80 * difficulty.enemySpeedMultiplier)
        let enemy = Enemy(
            id: UUID(),
            position: CGPoint(x: x, y: gameBounds.minY - 40),
            lane: lane,
            health: 1,
            sentinelType: type,
            speed: speed
        )
        enemies.append(enemy)
    }

    private func spawnPickup() {
        let lane = Int.random(in: 0..<laneCount, using: &rng)
        let kinds: [PickupKind] = [.aetherShard, .starprint, .phase, .overcharge]
        let kind = kinds.randomElement(using: &rng) ?? .aetherShard
        let x = gameBounds.minX + gameBounds.width * (CGFloat(lane) + 0.5) / CGFloat(laneCount)
        let pickup = Pickup(
            id: UUID(),
            position: CGPoint(x: x, y: gameBounds.minY - 20),
            lane: lane,
            kind: kind,
            speed: 60
        )
        pickups.append(pickup)
    }

    private func spawnProjectile() {
        guard gameBounds.width >= 50 else { return }
        let lumenX = gameBounds.minX + gameBounds.width * (CGFloat(currentLane) + 0.5) / CGFloat(laneCount)
        let lumenY = gameBounds.maxY - 70
        let projectile = Projectile(
            id: UUID(),
            position: CGPoint(x: lumenX, y: lumenY),
            speed: projectileSpeed
        )
        projectiles.append(projectile)
    }

    func moveLeft() {
        currentLane = max(0, currentLane - 1)
    }

    func moveRight() {
        currentLane = min(laneCount - 1, currentLane + 1)
    }

    func checkCollisions(lumenFrame: CGRect) {
        guard !phaseActive else { return }
        let hitbox = lumenFrame.insetBy(dx: -8, dy: -8)
        for enemy in enemies {
            let eRect = CGRect(x: enemy.position.x - 18, y: enemy.position.y - 18, width: 36, height: 36)
            if hitbox.intersects(eRect) {
                shields = max(0, shields - 1)
                enemies.removeAll { $0.id == enemy.id }
                combo = 0
                comboMultiplier = 1.0
                if shields <= 0 {
                    didFailAction = true
                    stopGameLoop()
                }
                return
            }
        }

        for pickup in pickups {
            let pRect = CGRect(x: pickup.position.x - 14, y: pickup.position.y - 14, width: 28, height: 28)
            if hitbox.intersects(pRect) {
                applyPickup(pickup.kind)
                pickups.removeAll { $0.id == pickup.id }
            }
        }
    }

    private func applyPickup(_ kind: PickupKind) {
        let mult = difficulty.rewardMultiplier
        switch kind {
        case .aetherShard:
            shardsEarnedThisRun += Int(1 * mult)
        case .starprint:
            starprintsEarnedThisRun += Int(1 * mult)
        case .phase:
            phaseActive = true
            phaseEndAtGameTime = timeInRun + 2.0 + playerStats.phaseDurationBonus
        case .overcharge:
            overchargeActive = true
            overchargeEndAtGameTime = timeInRun + 5.0
        }
    }

    func selectUpgrade(_ upgradeId: String) {
        guard !upgradeId.isEmpty else { return }
        chosenUpgradeIds.append(upgradeId)
        guard let def = UpgradeDefinition.all.first(where: { $0.id == upgradeId }) else { return }
        def.apply(&playerStats)
    }

    func advanceFloor() {
        currentFloor += 1
    }

    func randomUpgrades(count: Int) -> [UpgradeDefinition] {
        let available = UpgradeDefinition.all.filter { !chosenUpgradeIds.contains($0.id) }
        let shuffled = available.shuffled(using: &rng)
        return Array(shuffled.prefix(count))
    }

    func saveRunForContinue() {
        let run = SavedRunState(
            floorNumber: currentFloor,
            difficulty: difficulty,
            runSeed: runSeed,
            upgradesChosen: chosenUpgradeIds,
            shardsEarnedThisRun: shardsEarnedThisRun,
            starprintsEarnedThisRun: starprintsEarnedThisRun,
            lastPlayedAt: Date()
        )
        PersistenceStore.shared.savedRunState = run
    }

    func persistStats(floorsCleared: Int, bestCombo: Int) {
        let store = PersistenceStore.shared
        store.aetherShards += shardsEarnedThisRun
        store.starprints += starprintsEarnedThisRun
        var stats = store.gameStats
        stats.highestFloor = max(stats.highestFloor, currentFloor)
        stats.totalRuns += 1
        stats.totalFloorsCleared += floorsCleared
        stats.totalShards += shardsEarnedThisRun
        stats.totalStarprints += starprintsEarnedThisRun
        stats.bestCombo = max(stats.bestCombo, bestCombo)
        stats.longestRunTime = max(stats.longestRunTime, timeInRun)
        store.gameStats = stats
    }
}

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
