//
//  GlyphSyncView.swift
//  DF862b
//

import SwiftUI

struct GlyphSyncView: View {
    @ObservedObject var viewModel: HackViewModel
    let onComplete: () -> Void

    var body: some View {
        ZStack {
            Theme.primaryBackground.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Sync the runes to open the gate.")
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                if viewModel.timeRemaining > 0 && !viewModel.isComplete {
                    Text("Time: \(Int(viewModel.timeRemaining))s")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }

                glyphGrid
                    .padding()

                if viewModel.isComplete {
                    Text("Gate open!")
                        .font(.headline)
                        .foregroundColor(Theme.success)
                    Button(action: onComplete) {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(Theme.primaryBackground)
                            .frame(width: 160, height: Theme.buttonMinHeight)
                            .background(Theme.secondaryAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }

                if viewModel.didFail {
                    Text("Time's up — you can still proceed with a penalty.")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                    Button(action: onComplete) {
                        Text("Proceed anyway")
                            .font(.headline)
                            .foregroundColor(Theme.primaryBackground)
                            .frame(width: 180, height: Theme.buttonMinHeight)
                            .background(Theme.danger)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var glyphGrid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: viewModel.columnCount)
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Array(viewModel.tiles.enumerated()), id: \.element.id) { index, tile in
                GlyphTileView(
                    tile: tile,
                    index: index,
                    onTap: { viewModel.reveal(index: index) }
                )
            }
        }
        .aspectRatio(CGFloat(viewModel.columnCount) / CGFloat(viewModel.rowCount), contentMode: .fit)
    }
}

struct GlyphTileView: View {
    let tile: GlyphTile
    let index: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.surfaceCard)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.surfaceStroke, lineWidth: 1))
                if tile.isMatched {
                    runeShape(tile.runeIndex)
                        .foregroundColor(Theme.success)
                } else if tile.isRevealed {
                    runeShape(tile.runeIndex)
                        .foregroundColor(Theme.primaryAccent)
                } else {
                    Image(systemName: "questionmark")
                        .font(.title2)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .disabled(tile.isRevealed || tile.isMatched)
    }

    private func runeShape(_ runeIndex: Int) -> some View {
        let sides = min(6, runeIndex + 3)
        return RunePolygon(sides: sides)
            .stroke(lineWidth: 3)
            .padding(12)
    }
}

struct RunePolygon: Shape {
    let sides: Int
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.4
        var path = Path()
        for i in 0..<sides {
            let angle = Double(i) * (2 * .pi / Double(sides)) - .pi / 2
            let p = CGPoint(x: center.x + r * CGFloat(cos(angle)), y: center.y + r * CGFloat(sin(angle)))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}
