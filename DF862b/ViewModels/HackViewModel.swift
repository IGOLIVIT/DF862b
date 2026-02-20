//
//  HackViewModel.swift
//  DF862b
//

import SwiftUI
import Combine

@MainActor
final class HackViewModel: ObservableObject {
    @Published var tiles: [GlyphTile] = []
    @Published var revealedIndices: [Int] = []
    @Published var matchedPairs: Int = 0
    @Published var isComplete: Bool = false
    @Published var timeRemaining: TimeInterval = 30
    @Published var didFail: Bool = false

    let totalPairs: Int
    let previewTime: TimeInterval
    let columnCount: Int
    let rowCount: Int

    private var timer: AnyCancellable?
    private var runeCount: Int { totalPairs * 2 }

    init(floor: Int, difficulty: Difficulty) {
        if floor <= 3 {
            totalPairs = 3
            columnCount = 3
            rowCount = 2
        } else {
            totalPairs = 4
            columnCount = 4
            rowCount = 2
        }
        previewTime = difficulty.glyphPreviewTime
        tiles = []
        generateTiles()
    }

    func generateTiles() {
        var runeIndices: [Int] = (0..<totalPairs).flatMap { [$0, $0] }
        runeIndices.shuffle()
        tiles = runeIndices.enumerated().map { index, runeIndex in
            GlyphTile(id: UUID(), runeIndex: runeIndex, isRevealed: true, isMatched: false)
        }
    }

    func startPreview() {
        tiles = tiles.map { GlyphTile(id: $0.id, runeIndex: $0.runeIndex, isRevealed: true, isMatched: false) }
    }

    func hideTiles() {
        tiles = tiles.map { GlyphTile(id: $0.id, runeIndex: $0.runeIndex, isRevealed: false, isMatched: $0.isMatched) }
        revealedIndices = []
        startTimer()
    }

    func startTimer() {
        timeRemaining = 30
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.timeRemaining -= 0.1
                if self.timeRemaining <= 0 {
                    self.timer?.cancel()
                    self.didFail = true
                }
            }
    }

    func reveal(index: Int) {
        guard index >= 0, index < tiles.count else { return }
        guard !tiles[index].isRevealed, !tiles[index].isMatched else { return }
        guard revealedIndices.count < 2 else { return }

        tiles[index].isRevealed = true
        revealedIndices.append(index)

        if revealedIndices.count == 2 {
            let a = revealedIndices[0]
            let b = revealedIndices[1]
            if tiles[a].runeIndex == tiles[b].runeIndex {
                tiles[a].isMatched = true
                tiles[b].isMatched = true
                matchedPairs += 1
                revealedIndices = []
                if matchedPairs >= totalPairs {
                    timer?.cancel()
                    isComplete = true
                }
            } else {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    self.flipBack(a: a, b: b)
                }
            }
        }
    }

    private func flipBack(a: Int, b: Int) {
        guard a < tiles.count, b < tiles.count else { return }
        tiles[a].isRevealed = false
        tiles[b].isRevealed = false
        revealedIndices = []
    }

    func cancelTimer() {
        timer?.cancel()
    }
}
