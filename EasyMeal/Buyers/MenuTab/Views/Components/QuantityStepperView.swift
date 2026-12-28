//
//  QuantityStepperView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 28/12/26.
//

import SwiftUI
import UIKit

struct QuantityStepperView: View {
    let quantity: Int
    var isEnabled: Bool = true
    var isCompact: Bool = true
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    private var iconSize: CGFloat { isCompact ? 28 : 36 }
    private var fontSize: Font { isCompact ? .subheadline.weight(.semibold) : .title3.weight(.bold) }
    private var minCountWidth: CGFloat { isCompact ? 24 : 36 }

    var body: some View {
        HStack(spacing: isCompact ? 6 : 12) {
            Button {
                guard isEnabled, quantity > 0 else { return }
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                onDecrement()
            } label: {
                Image(systemName: "minus")
                    .font(isCompact ? .caption.weight(.bold) : .subheadline.weight(.bold))
                    .foregroundColor(quantity > 0 && isEnabled ? AppColors.Brand.primaryOrange : AppColors.Accent.disabled)
                    .frame(width: iconSize, height: iconSize)
                    .background(
                        Circle()
                            .fill(quantity > 0 && isEnabled ? AppColors.Brand.primaryOrange.opacity(0.14) : AppColors.SystemGray.gray5)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!isEnabled || quantity == 0)
            .accessibilityLabel("Diminuir quantidade")

            Text("\(quantity)")
                .font(fontSize)
                .monospacedDigit()
                .foregroundColor(quantity > 0 ? AppColors.Text.primary : AppColors.Text.secondary)
                .frame(minWidth: minCountWidth)
                .contentTransition(.numericText())
                .accessibilityLabel("Quantidade: \(quantity)")

            Button {
                guard isEnabled else { return }
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                onIncrement()
            } label: {
                Image(systemName: "plus")
                    .font(isCompact ? .caption.weight(.bold) : .subheadline.weight(.bold))
                    .foregroundColor(isEnabled ? .white : AppColors.Accent.disabled)
                    .frame(width: iconSize, height: iconSize)
                    .background(
                        Circle()
                            .fill(isEnabled ? AppColors.Brand.primaryOrange : AppColors.SystemGray.gray5)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!isEnabled)
            .accessibilityLabel("Aumentar quantidade")
        }
        .padding(.horizontal, isCompact ? 6 : 10)
        .padding(.vertical, isCompact ? 4 : 6)
        .background(
            Capsule()
                .fill(quantity > 0 ? AppColors.Brand.primaryOrange.opacity(0.08) : AppColors.SystemGray.gray6)
        )
        .overlay(
            Capsule()
                .stroke(quantity > 0 ? AppColors.Brand.primaryOrange.opacity(0.35) : Color.clear, lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.15), value: quantity)
    }
}
