//
//  SpirebreakGameView.swift
//  DF862b
//

import SwiftUI

enum GamePhase {
    case action
    case glyphSync
    case upgradePicker
    case runSummary
}

struct SpirebreakGameView: View {
    let difficulty: Difficulty
    let runSeed: UInt64?
    @ObservedObject var appState: AppStateViewModel

    @StateObject private var gameVM: GameViewModel
    @State private var phase: GamePhase = .action
    @State private var hackVM: HackViewModel?
    @State private var hackPreviewDone = false
    @State private var bestComboThisRun: Int = 0
    @State private var floorsClearedThisRun: Int = 0
    @State private var lastRunShards: Int = 0
    @State private var lastRunStarprints: Int = 0
    @State private var lastRunTime: TimeInterval = 0
    @State private var showPauseOverlay: Bool = false
    #if DEBUG
    @State private var showDebug = false
    @State private var fps: Double = 0
    @State private var lastFpsUpdate = Date()
    #endif

    init(difficulty: Difficulty, runSeed: UInt64?, appState: AppStateViewModel) {
        self.difficulty = difficulty
        self.runSeed = runSeed
        self.appState = appState
        let seed = runSeed ?? UInt64.random(in: 0..<UInt64.max)
        _gameVM = StateObject(wrappedValue: GameViewModel(difficulty: difficulty, seed: seed))
    }

    var body: some View {
        ZStack {
            switch phase {
            case .action:
                actionStageView
            case .glyphSync:
                if let hack = hackVM {
                    GlyphSyncView(viewModel: hack, onComplete: onGlyphComplete)
                }
            case .upgradePicker:
                UpgradePickerView(
                    upgrades: gameVM.randomUpgrades(count: 3),
                    onSelect: onUpgradeSelected
                )
            case .runSummary:
                RunSummaryView(
                    floorsCleared: floorsClearedThisRun,
                    shards: lastRunShards,
                    starprints: lastRunStarprints,
                    bestCombo: bestComboThisRun,
                    timeSurvived: lastRunTime,
                    onRunAgain: {
                        appState.replacePath(with: .game(difficulty: difficulty, runSeed: nil))
                    },
                    onHome: { appState.goHome() }
                )
            }
        }
        .onAppear(perform: onAppear)
        #if DEBUG
        .overlay(alignment: .topLeading) {
            if showDebug { debugOverlay }
        }
        .onTapGesture(count: 3) { showDebug.toggle() }
        #endif
    }

    private var actionStageView: some View {
        GeometryReader { geo in
            let bounds = geo.frame(in: .local)
            ZStack {
                SpireBackgroundView(biome: SpireBiome.forFloor(gameVM.currentFloor))
                    .onAppear { gameVM.setBounds(bounds) }

                VStack(spacing: 0) {
                    actionHUD
                    actionPlayArea(bounds: bounds)
                }

                if showPauseOverlay {
                    pauseOverlay
                }
            }
        }
        .onAppear {
            if bestComboThisRun < gameVM.combo { bestComboThisRun = gameVM.combo }
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Paused")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.textPrimary)
                VStack(spacing: 12) {
                    Button(action: {
                        gameVM.resume()
                        showPauseOverlay = false
                    }) {
                        Text("Resume")
                            .font(.headline)
                            .foregroundColor(Theme.primaryBackground)
                            .frame(width: 200, height: Theme.buttonMinHeight)
                            .background(Theme.secondaryAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    Button(action: {
                        gameVM.saveRunForContinue()
                        appState.goHome()
                    }) {
                        Text("Exit")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                            .frame(width: 200, height: Theme.buttonMinHeight)
                            .background(Theme.surfaceCard)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.surfaceStroke, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Theme.outerPadding)
        }
    }

    private var actionHUD: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Floor \(gameVM.currentFloor)")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Button(action: {
                    gameVM.pause()
                    showPauseOverlay = true
                }) {
                    Image(systemName: "pause.circle.fill")
                        .font(.title2)
                        .foregroundColor(Theme.textPrimary)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 4)
                HStack(spacing: 4) {
                    ForEach(0..<gameVM.maxShields, id: \.self) { i in
                        Image(systemName: i < gameVM.shields ? "shield.fill" : "shield")
                            .foregroundColor(i < gameVM.shields ? Theme.glowCyan : Theme.textSecondary)
                    }
                }
                Spacer()
                Text("Combo: \(gameVM.combo)")
                    .font(.caption)
                    .foregroundColor(Theme.secondaryAccent)
            }
            .padding(.horizontal, Theme.outerPadding)

            ProgressView(value: gameVM.floorIntegrity, total: 100)
                .tint(Theme.primaryAccent)
                .background(Theme.surfaceCard)
                .scaleEffect(y: 1.2)
                .padding(.horizontal, Theme.outerPadding)

            HStack(spacing: 12) {
                Label("\(gameVM.shardsEarnedThisRun)", systemImage: "sparkles")
                    .font(.caption)
                    .foregroundColor(Theme.glowCyan)
                Label("\(gameVM.starprintsEarnedThisRun)", systemImage: "doc.fill")
                    .font(.caption)
                    .foregroundColor(Theme.secondaryAccent)
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(Theme.primaryBackground.opacity(0.8))
    }

    private func actionPlayArea(bounds: CGRect) -> some View {
        ZStack(alignment: .bottom) {
            ForEach(gameVM.enemies) { enemy in
                SentinelView(type: enemy.sentinelType)
                    .position(enemy.position)
            }
            ForEach(gameVM.pickups) { pickup in
                PickupView(kind: pickup.kind)
                    .position(pickup.position)
            }
            ForEach(gameVM.projectiles) { projectile in
                ProjectileView()
                    .position(projectile.position)
            }
            LumenCharacterView(
                size: 44,
                bobOffset: 0,
                isInvulnerable: gameVM.phaseActive
            )
            .position(lumenPosition(bounds: bounds))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let laneWidth = bounds.width / 3
                    if value.translation.width < -laneWidth / 2 { gameVM.moveLeft() }
                    else if value.translation.width > laneWidth / 2 { gameVM.moveRight() }
                }
        )
        .onChange(of: gameVM.enemies.count, perform: { _ in
            if gameVM.combo > bestComboThisRun { bestComboThisRun = gameVM.combo }
        })
        .onChange(of: gameVM.didFailAction, perform: { failed in
            if failed { endRunFailed() }
        })
        .onChange(of: gameVM.isActionComplete, perform: { complete in
            if complete { startGlyphPhase() }
        })
    }

    private func lumenPosition(bounds: CGRect) -> CGPoint {
        let laneWidth = bounds.width / CGFloat(3)
        let x = bounds.minX + laneWidth * (CGFloat(gameVM.currentLane) + 0.5)
        let y = bounds.maxY - 70
        return CGPoint(x: x, y: y)
    }

    private func onAppear() {
        let saved = PersistenceStore.shared.savedRunState
        if let run = saved, run.runSeed == gameVM.runSeed {
            gameVM.restoreFromSavedRun(run)
            floorsClearedThisRun = run.floorNumber - 1
        }
        if gameVM.currentFloor == 1 && gameVM.chosenUpgradeIds.isEmpty {
            gameVM.startRun()
        } else {
            gameVM.startFloor()
        }
    }

    private func startGlyphPhase() {
        gameVM.stopGameLoop()
        if gameVM.combo > bestComboThisRun { bestComboThisRun = gameVM.combo }
        floorsClearedThisRun = gameVM.currentFloor
        hackVM = HackViewModel(floor: gameVM.currentFloor, difficulty: difficulty)
        hackVM?.startPreview()
        phase = .glyphSync
        hackPreviewDone = false
        DispatchQueue.main.asyncAfter(deadline: .now() + (hackVM?.previewTime ?? 1.5)) {
            hackVM?.hideTiles()
            hackPreviewDone = true
        }
    }

    private func onGlyphComplete() {
        hackVM?.cancelTimer()
        if hackVM?.didFail == true && gameVM.shields > 0 {
            gameVM.shields -= 1
        }
        hackVM = nil
        phase = .upgradePicker
    }

    private func onUpgradeSelected(_ upgradeId: String) {
        gameVM.selectUpgrade(upgradeId)
        gameVM.advanceFloor()
        gameVM.saveRunForContinue()
        phase = .action
        gameVM.startFloor()
    }

    private func endRunFailed() {
        gameVM.stopGameLoop()
        lastRunShards = gameVM.shardsEarnedThisRun
        lastRunStarprints = gameVM.starprintsEarnedThisRun
        lastRunTime = gameVM.timeInRun
        if gameVM.combo > bestComboThisRun { bestComboThisRun = gameVM.combo }
        gameVM.persistStats(floorsCleared: floorsClearedThisRun, bestCombo: bestComboThisRun)
        PersistenceStore.shared.savedRunState = nil
        phase = .runSummary
    }

    #if DEBUG
    private var debugOverlay: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("FPS: \(Int(fps))")
            Text("Enemies: \(gameVM.enemies.count)")
            Text("Seed: \(gameVM.runSeed)")
        }
        .font(.caption2)
        .foregroundColor(.white)
        .padding(8)
        .background(Color.black.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .padding(8)
    }
    #endif
}

struct SentinelView: View {
    let type: SentinelType

    var body: some View {
        ZStack {
            if type == .triangle {
                Triangle()
                    .stroke(Theme.danger, lineWidth: 2)
                    .frame(width: 32, height: 32)
            } else {
                Hexagon()
                    .stroke(Theme.primaryAccent, lineWidth: 2)
                    .frame(width: 28, height: 28)
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX, cy = rect.midY
        let r = min(rect.width, rect.height) * 0.45
        for i in 0..<6 {
            let angle = Double(i) * .pi / 3 - .pi / 6
            let x = cx + r * CGFloat(cos(angle))
            let y = cy + r * CGFloat(sin(angle))
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        p.closeSubpath()
        return p
    }
}

struct PickupView: View {
    let kind: PickupKind

    var body: some View {
        ZStack {
            switch kind {
            case .aetherShard:
                Circle()
                    .fill(Theme.glowCyan.opacity(0.8))
                    .frame(width: 16, height: 16)
            case .starprint:
                RoundedRectangle(cornerRadius: 4)
                    .fill(Theme.secondaryAccent.opacity(0.9))
                    .frame(width: 14, height: 18)
            case .phase, .overcharge:
                Circle()
                    .fill(Theme.primaryAccent.opacity(0.8))
                    .frame(width: 16, height: 16)
            }
        }
    }
}

struct ProjectileView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(
                        colors: [Theme.glowCyan, Theme.primaryAccent],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .frame(width: 6, height: 18)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Theme.textPrimary.opacity(0.6), lineWidth: 1)
                )
        }
        .shadow(color: Theme.glowCyan.opacity(0.8), radius: 3)
    }
}

struct RunSummaryView: View {
    let floorsCleared: Int
    let shards: Int
    let starprints: Int
    let bestCombo: Int
    let timeSurvived: TimeInterval
    let onRunAgain: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Theme.primaryBackground.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Run complete")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.textPrimary)
                VStack(alignment: .leading, spacing: 8) {
                    summaryRow("Floors cleared", "\(floorsCleared)")
                    summaryRow("Aether Shards", "\(shards)")
                    summaryRow("Starprints", "\(starprints)")
                    summaryRow("Best combo", "\(bestCombo)")
                    summaryRow("Time", formatTime(timeSurvived))
                }
                .padding(Theme.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))

                HStack(spacing: 12) {
                    Button(action: onRunAgain) {
                        Text("Run Again")
                            .font(.headline)
                            .foregroundColor(Theme.primaryBackground)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.buttonMinHeight)
                            .background(Theme.secondaryAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    Button(action: onHome) {
                        Text("Home")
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
                .padding(.horizontal)
            }
            .padding(Theme.outerPadding)
        }
    }

    private func summaryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value).fontWeight(.medium).foregroundColor(Theme.textPrimary)
        }
    }

    private func formatTime(_ s: TimeInterval) -> String {
        let m = Int(s) / 60
        let sec = Int(s) % 60
        return "\(m):\(sec < 10 ? "0" : "")\(sec)"
    }
}
