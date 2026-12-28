//
//  MenuItemDetailView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct MenuItemDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    let item: MenuItem
    let seller: Seller
    let quantity: Int
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    private var subtotal: Double {
        item.price * Double(quantity)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    imageGallerySection

                    VStack(alignment: .leading, spacing: 14) {
                        // Título e preço unitário
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.title2)
                                    .fontWeight(.bold)

                                Text(seller.businessName)
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.Text.secondary)
                            }

                            Spacer()

                            Text(item.formattedPrice)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.Accent.secondary)
                        }

                        // Badges
                        HStack(spacing: 10) {
                            Label(item.category, systemImage: AppIcons.Misc.tag)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(AppColors.Accent.primary.opacity(0.12))
                                .foregroundColor(AppColors.Accent.primary)
                                .clipShape(Capsule())

                            Label("\(item.preparationTime) min", systemImage: AppIcons.Misc.timer)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(AppColors.Brand.primaryOrange.opacity(0.12))
                                .foregroundColor(AppColors.Brand.primaryOrange)
                                .clipShape(Capsule())

                            if !item.isAvailable {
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

                        Divider()
                        
                        // Descrição
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Descrição")
                                .font(.headline)

                            Text(item.description.isEmpty ? "Sem descrição informada." : item.description)
                                .font(.body)
                                .foregroundColor(AppColors.Text.secondary)
                        }

                        // Ingredientes
                        if let ingredients = item.ingredients, !ingredients.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Ingredientes")
                                    .font(.headline)

                                LazyVGrid(
                                    columns: [GridItem(.adaptive(minimum: 110), spacing: 8)],
                                    alignment: .leading,
                                    spacing: 8
                                ) {
                                    ForEach(ingredients, id: \.self) { ingredient in
                                        Text(ingredient)
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .frame(maxWidth: .infinity)
                                            .background(AppColors.SystemGray.gray6)
                                            .foregroundColor(AppColors.Text.primary)
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }

                        Divider()

                        // Seletor de quantidade sincronizado (começando em 0)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Quantidade")
                                    .font(.headline)
                                Text(quantity == 0 ? "Toque em + para adicionar ao pedido" : "Subtotal: \(subtotal.formattedAsCurrency)")
                                    .font(.caption)
                                    .foregroundColor(quantity > 0 ? AppColors.Brand.primaryOrange : AppColors.Text.secondary)
                            }

                            Spacer()

                            QuantityStepperView(
                                quantity: quantity,
                                isEnabled: item.isAvailable,
                                isCompact: false,
                                onDecrement: onDecrement,
                                onIncrement: onIncrement
                            )
                        }
                        .padding()
                        .background(AppColors.Background.primary)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("Detalhes do Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if item.isAvailable {
                    Button {
                        dismiss()
                    } label: {
                        HStack {
                            Text(quantity > 0 ? "Confirmar (\(quantity)x)" : "Voltar ao Cardápio")
                                .fontWeight(.semibold)
                            Spacer()
                            if quantity > 0 {
                                Text(subtotal.formattedAsCurrency)
                                    .fontWeight(.bold)
                            }
                        }
                        .padding()
                        .background(quantity > 0 ? AppColors.Brand.primaryOrange : AppColors.Accent.primary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding()
                    .background(AppColors.Background.secondary)
                    .shadow(color: AppColors.Shadow.soft, radius: 6, y: -2)
                }
            }
        }
    }

    @ViewBuilder
    private var imageGallerySection: some View {
        let validURLs = item.imageURLs.compactMap { URL(string: $0) }
        if validURLs.isEmpty {
            Rectangle()
                .fill(AppColors.SystemGray.gray6)
                .frame(height: 240)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: AppIcons.Food.forkKnife)
                            .font(.system(size: 48))
                            .foregroundColor(AppColors.Accent.disabled)
                        Text("Sem imagem cadastrada")
                            .font(.caption)
                            .foregroundColor(AppColors.Text.secondary)
                    }
                )
        } else if validURLs.count == 1, let singleURL = validURLs.first {
            AsyncImage(url: singleURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    galleryFallback
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(AppColors.SystemGray.gray6)
                @unknown default:
                    galleryFallback
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 260)
            .clipped()
        } else {
            TabView {
                ForEach(Array(validURLs.enumerated()), id: \.offset) { _, url in
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            galleryFallback
                        case .empty:
                            ProgressView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(AppColors.SystemGray.gray6)
                        @unknown default:
                            galleryFallback
                        }
                    }
                    .clipped()
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .frame(height: 260)
        }
    }

    private var galleryFallback: some View {
        Rectangle()
            .fill(AppColors.SystemGray.gray6)
            .overlay(
                Image(systemName: AppIcons.Communication.photo)
                    .font(.largeTitle)
                    .foregroundColor(AppColors.Accent.disabled)
            )
    }
}
