//
//  SpireBackgroundView.swift
//  DF862b
//

import SwiftUI

enum SpireBiome {
    case nebulaVault
    case auricFoundry
    case abyssLattice

    static func forFloor(_ floor: Int) -> SpireBiome {
        let index = (floor - 1) / 10 % 3
        switch index {
        case 0: return .nebulaVault
        case 1: return .auricFoundry
        default: return .abyssLattice
        }
    }
}

struct SpireBackgroundView: View {
    let biome: SpireBiome
    var starfieldOffset: CGFloat = 0

    var body: some View {
        ZStack {
            baseGradient
            starfield
            runeOverlay
        }
        .ignoresSafeArea()
    }

    private var baseGradient: some View {
        LinearGradient(
            colors: [Theme.primaryBackground, Theme.surfaceCard],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var starfield: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let count = 80
                for i in 0..<count {
                    let x = CGFloat((i * 31 + Int(starfieldOffset)) % Int(size.width + 200)) - 100
                    let y = CGFloat((i * 17) % Int(size.height + 100)) - 50
                    let r = CGFloat((i % 3) + 1)
                    let rect = CGRect(x: x, y: y, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(Theme.textPrimary.opacity(0.4 + Double(i % 5) * 0.1)))
                }
            }
        }
    }

    private var runeOverlay: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    runeLine(at: CGPoint(x: geo.size.width * (0.2 + CGFloat(i) * 0.15), y: geo.size.height * 0.3 + CGFloat(i % 2) * 0.2))
                }
            }
        }
        .opacity(0.15)
    }

    private func runeLine(at point: CGPoint) -> some View {
        Circle()
            .stroke(Theme.primaryAccent, lineWidth: 1)
            .frame(width: 20, height: 20)
            .position(point)
    }
}

struct NebulaVaultBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("PrimaryBackground"),
                    Color("SurfaceCard").opacity(0.8),
                    Color("PrimaryAccent").opacity(0.15)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }
}

struct AuricFoundryBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("PrimaryBackground"),
                    Color("SurfaceCard"),
                    Color("SecondaryAccent").opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}

struct AbyssLatticeBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("PrimaryBackground"),
                    Color("SurfaceCard"),
                    Color("GlowCyan").opacity(0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }
}

#Preview("Nebula") {
    SpireBackgroundView(biome: .nebulaVault)
        .frame(height: 300)
}
