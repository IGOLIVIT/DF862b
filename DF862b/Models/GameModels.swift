//
//  GameModels.swift
//  DF862b
//

import Foundation
import CoreGraphics

// MARK: - Difficulty

enum Difficulty: String, Codable, CaseIterable {
    case calm
    case focus
    case surge

    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .focus: return "Focus"
        case .surge: return "Surge"
        }
    }

    var description: String {
        switch self {
        case .calm: return "Slower enemies, longer glyph preview, standard rewards."
        case .focus: return "Moderate speed, balanced challenge, 1.25× rewards."
        case .surge: return "Fast enemies, short preview, 1.5× rewards."
        }
    }

    var enemySpeedMultiplier: Double {
        switch self {
        case .calm: return 0.75
        case .focus: return 1.0
        case .surge: return 1.35
        }
    }

    var projectileSpeedMultiplier: Double {
        switch self {
        case .calm: return 0.9
        case .focus: return 1.0
        case .surge: return 1.2
        }
    }

    var glyphPreviewTime: TimeInterval {
        switch self {
        case .calm: return 2.0
        case .focus: return 1.5
        case .surge: return 1.0
        }
    }

    var rewardMultiplier: Double {
        switch self {
        case .calm: return 1.0
        case .focus: return 1.25
        case .surge: return 1.5
        }
    }
}

// MARK: - Stats

struct GameStats: Codable, Equatable {
    var highestFloor: Int = 0
    var totalRuns: Int = 0
    var totalFloorsCleared: Int = 0
    var totalShards: Int = 0
    var totalStarprints: Int = 0
    var bestCombo: Int = 0
    var longestRunTime: TimeInterval = 0
}

// MARK: - Run state (for Continue)

struct SavedRunState: Codable {
    var floorNumber: Int
    var difficulty: Difficulty
    var runSeed: UInt64
    var upgradesChosen: [String]
    var shardsEarnedThisRun: Int
    var starprintsEarnedThisRun: Int
    var lastPlayedAt: Date
}

// MARK: - Upgrade definition

struct UpgradeDefinition: Identifiable {
    let id: String
    let name: String
    let description: String
    let rarity: UpgradeRarity
    let apply: (inout PlayerStats) -> Void

    static let all: [UpgradeDefinition] = [
        UpgradeDefinition(id: "prism_output", name: "Prism Output", description: "+10% fire rate", rarity: .common) { stats in
            stats.fireRateMultiplier *= 1.1
        },
        UpgradeDefinition(id: "auric_plating", name: "Auric Plating", description: "+1 max shield (cap 5)", rarity: .rare) { stats in
            stats.maxShields = min(5, stats.maxShields + 1)
        },
        UpgradeDefinition(id: "vector_drift", name: "Vector Drift", description: "+12% move speed", rarity: .common) { stats in
            stats.moveSpeedMultiplier *= 1.12
        },
        UpgradeDefinition(id: "rune_magnet", name: "Rune Magnet", description: "Pickups slightly attracted", rarity: .rare) { stats in
            stats.pickupMagnet = true
        },
        UpgradeDefinition(id: "phase_echo", name: "Phase Echo", description: "Phase lasts +0.5s", rarity: .rare) { stats in
            stats.phaseDurationBonus += 0.5
        },
        UpgradeDefinition(id: "combo_stabilizer", name: "Combo Stabilizer", description: "Combo decays slower", rarity: .epic) { stats in
            stats.comboDecayMultiplier *= 0.7
        },
        UpgradeDefinition(id: "burst_core", name: "Burst Core", description: "+15% projectile speed", rarity: .common) { stats in
            stats.projectileSpeedMultiplier *= 1.15
        },
        UpgradeDefinition(id: "shield_regen", name: "Shield Regen", description: "Regen 1 shield every 5 floors", rarity: .epic) { stats in
            stats.shieldRegenEveryFloors = 5
        }
    ]
}

enum UpgradeRarity: String, Codable {
    case common
    case rare
    case epic

    var colorName: String {
        switch self {
        case .common: return "TextSecondary"
        case .rare: return "PrimaryAccent"
        case .epic: return "SecondaryAccent"
        }
    }
}

// MARK: - Player stats (runtime, not persisted as-is; derived from upgrades)

struct PlayerStats {
    var fireRateMultiplier: Double = 1.0
    var maxShields: Int = 3
    var moveSpeedMultiplier: Double = 1.0
    var pickupMagnet: Bool = false
    var phaseDurationBonus: TimeInterval = 0
    var comboDecayMultiplier: Double = 1.0
    var projectileSpeedMultiplier: Double = 1.0
    var shieldRegenEveryFloors: Int? = nil
}

// MARK: - Enemy (runtime)

struct Enemy: Identifiable {
    let id: UUID
    var position: CGPoint
    var lane: Int
    var health: Int
    var sentinelType: SentinelType
    var speed: CGFloat
}

enum SentinelType: Int, CaseIterable {
    case triangle = 0
    case hex = 1
}

// MARK: - Pickup (runtime)

struct Pickup: Identifiable {
    let id: UUID
    var position: CGPoint
    var lane: Int
    var kind: PickupKind
    var speed: CGFloat
}

enum PickupKind {
    case aetherShard
    case starprint
    case phase
    case overcharge
}

// MARK: - Projectile (player shot)

struct Projectile: Identifiable {
    let id: UUID
    var position: CGPoint
    let speed: CGFloat
}

// MARK: - Glyph Sync (puzzle)

struct GlyphTile: Identifiable {
    let id: UUID
    let runeIndex: Int
    var isRevealed: Bool
    var isMatched: Bool
}
