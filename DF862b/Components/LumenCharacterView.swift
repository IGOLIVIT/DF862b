//
//  LumenCharacterView.swift
//  DF862b
//

import SwiftUI

struct LumenCharacterView: View {
    var size: CGFloat = 44
    var bobOffset: CGFloat = 0
    var isInvulnerable: Bool = false

    var body: some View {
        ZStack {
            outerGlow
            prismShape
            innerGlow
        }
        .frame(width: size, height: size)
        .offset(y: bobOffset)
        .opacity(isInvulnerable ? 0.5 : 1.0)
    }

    private var outerGlow: some View {
        RoundedRectangle(cornerRadius: size * 0.3)
            .fill(
                RadialGradient(
                    colors: [Theme.glowCyan.opacity(0.6), Theme.primaryAccent.opacity(0.3), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: size * 0.8
                )
            )
            .frame(width: size * 1.4, height: size * 1.4)
            .blur(radius: 4)
    }

    private var prismShape: some View {
        Diamond()
            .fill(
                LinearGradient(
                    colors: [Theme.glowCyan, Theme.primaryAccent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size * 0.7, height: size * 0.7)
            .overlay(
                Diamond()
                    .stroke(Theme.textPrimary.opacity(0.8), lineWidth: 2)
            )
    }

    private var innerGlow: some View {
        Diamond()
            .fill(Theme.textPrimary.opacity(0.3))
            .frame(width: size * 0.35, height: size * 0.35)
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    ZStack {
        Color("PrimaryBackground").ignoresSafeArea()
        LumenCharacterView(bobOffset: 4)
    }
}
