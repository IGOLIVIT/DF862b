//
//  UpgradePickerView.swift
//  DF862b
//

import SwiftUI

struct UpgradePickerView: View {
    let upgrades: [UpgradeDefinition]
    let onSelect: (String) -> Void

    var body: some View {
        ZStack {
            Theme.primaryBackground.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Choose an upgrade")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.textPrimary)
                Text("Floor complete. Strengthen Lumen for the next.")
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    if upgrades.isEmpty {
                        Text("All upgrades collected. Continue to the next floor.")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                        Button(action: { onSelect("") }) {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(Theme.primaryBackground)
                                .frame(width: 200, height: Theme.buttonMinHeight)
                                .background(Theme.secondaryAccent)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    } else {
                        ForEach(upgrades) { upgrade in
                            Button(action: { onSelect(upgrade.id) }) {
                                HStack(spacing: 12) {
                                    upgradeIcon(upgrade.rarity)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(upgrade.name)
                                            .font(.headline)
                                            .foregroundColor(Theme.textPrimary)
                                        Text(upgrade.description)
                                            .font(.caption)
                                            .foregroundColor(Theme.textSecondary)
                                    }
                                    Spacer()
                                    Text(upgrade.rarity.rawValue.capitalized)
                                        .font(.caption2)
                                        .foregroundColor(Color(upgrade.rarity.colorName))
                                }
                                .padding(Theme.cardPadding)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.surfaceCard)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.surfaceStroke, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(Theme.outerPadding)
        }
    }

    private func upgradeIcon(_ rarity: UpgradeRarity) -> some View {
        Circle()
            .fill(Color(rarity.colorName).opacity(0.3))
            .frame(width: 44, height: 44)
            .overlay(
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(Color(rarity.colorName))
            )
    }
}
