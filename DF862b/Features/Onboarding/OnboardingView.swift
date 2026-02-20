//
//  OnboardingView.swift
//  DF862b
//

import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void
    @State private var page: Int = 0
    @State private var starOffset: CGFloat = 0
    @State private var lumenBob: CGFloat = 0
    @State private var runeProgress: CGFloat = 0

    var body: some View {
        ZStack {
            SpireBackgroundView(biome: .nebulaVault, starfieldOffset: starOffset)
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    page1.tag(0)
                    page2.tag(1)
                    page3.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                Button(action: {
                    if page < 2 {
                        page += 1
                    } else {
                        onComplete()
                    }
                }) {
                    Text(page < 2 ? "Next" : "Begin")
                        .font(.headline)
                        .foregroundColor(Theme.primaryBackground)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.buttonMinHeight)
                        .background(Theme.secondaryAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, Theme.outerPadding)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) { starOffset = 200 }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { lumenBob = 6 }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { runeProgress = 1 }
        }
    }

    private var page1: some View {
        VStack(spacing: 24) {
            Spacer()
            LumenCharacterView(size: 80, bobOffset: lumenBob)
            Text("A beacon wakes in the Spire.")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text("Climb floor by floor. Restore each level. Dodge sentinels, collect shards, and sync runes to open the next gate.")
                .font(.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Spacer()
        }
    }

    private var page2: some View {
        VStack(spacing: 24) {
            Spacer()
            LumenCharacterView(size: 72, bobOffset: lumenBob)
            Text("Dodge. Pierce. Restore.")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text("Each floor is an action stage. Fill the integrity bar by clearing enemies. Grab Aether Shards and Starprints. Choose upgrades between floors.")
                .font(.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Spacer()
        }
    }

    private var page3: some View {
        VStack(spacing: 24) {
            Spacer()
            glyphRuneIcon
            Text("Hack the gate.")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text("After each action stage, sync the runes: match pairs to unlock the gate. Then pick an upgrade and climb higher.")
                .font(.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Spacer()
        }
    }

    private var glyphRuneIcon: some View {
        ZStack {
            Circle()
                .stroke(Theme.primaryAccent, lineWidth: 2)
                .frame(width: 70, height: 70)
            Circle()
                .trim(from: 0, to: runeProgress * 0.8)
                .stroke(Theme.glowCyan, lineWidth: 2)
                .frame(width: 70, height: 70)
                .rotationEffect(.degrees(-90))
        }
    }
}
