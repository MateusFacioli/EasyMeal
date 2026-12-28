//
//  MenuItemCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct MenuItemCard: View {
    let item: MenuItem
    let quantity: Int
    let onDecrement: () -> Void
    let onIncrement: () -> Void
    let onTap: () -> Void

    private var subtotal: Double {
        item.price * Double(quantity)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                // Imagem do produto
                itemImageView
                    .frame(width: 86, height: 86)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .opacity(item.isAvailable ? 1.0 : 0.5)

                // Informações do produto
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.headline)
                        .foregroundColor(item.isAvailable ? AppColors.Text.primary : AppColors.Text.secondary)
                        .lineLimit(2)

                    if !item.description.isEmpty {
                        Text(item.description)
                            .font(.caption)
                            .foregroundColor(AppColors.Text.secondary)
                            .lineLimit(2)
                    }

                    HStack(spacing: 8) {
                        Label("\(item.preparationTime) min", systemImage: AppIcons.Misc.timer)
                            .font(.caption2)
                            .foregroundColor(AppColors.Text.secondary)

                        Text(item.category)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AppColors.SystemGray.gray6)
                            .foregroundColor(AppColors.Text.secondary)
                            .clipShape(Capsule())
                    }
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)

            Divider()

            // Rodapé: Preço unitário + subtotal (quando > 0) + seletor começando em 0
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.formattedPrice)
                        .font(.headline)
                        .foregroundColor(item.isAvailable ? AppColors.Accent.secondary : AppColors.Accent.disabled)

                    if quantity > 0 && item.isAvailable {
                        Text("Subtotal: \(subtotal.formattedAsCurrency)")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.Brand.primaryOrange)
                    }
                }

                Spacer()

                if item.isAvailable {
                    QuantityStepperView(
                        quantity: quantity,
                        isEnabled: true,
                        isCompact: true,
                        onDecrement: onDecrement,
                        onIncrement: onIncrement
                    )
                } else {
                    Text("Indisponível")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppColors.Accent.danger.opacity(0.12))
                        .foregroundColor(AppColors.Accent.danger)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(12)
        .background(AppColors.Background.card)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    quantity > 0 ? AppColors.Brand.primaryOrange.opacity(0.45) : AppColors.SystemGray.gray5,
                    lineWidth: quantity > 0 ? 1.5 : 1
                )
        )
        .shadow(color: AppColors.Shadow.soft, radius: 4, x: 0, y: 2)
    }

    @ViewBuilder
    private var itemImageView: some View {
        if let imageURL = item.primaryImageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    imagePlaceholder
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(AppColors.SystemGray.gray6)
                @unknown default:
                    imagePlaceholder
                }
            }
        } else {
            imagePlaceholder
        }
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(AppColors.SystemGray.gray6)
            .overlay(
                Image(systemName: AppIcons.Food.forkKnife)
                    .font(.title2)
                    .foregroundColor(AppColors.Accent.disabled)
            )
    }
}
