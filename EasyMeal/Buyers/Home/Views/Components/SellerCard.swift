//
//  SellerCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct SellerCard: View {
    let seller: Seller
    let isFavorite: Bool
    let onToggleFavorite: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                // Imagem do Comerciante
                if let profileImageURL = seller.profileImageURL,
                   let url = URL(string: profileImageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: AppIcons.Business.storeCircle)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: AppIcons.Business.storeCircle)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60, height: 60)
                        .foregroundColor(AppColors.Accent.primary)
                        .background(AppColors.Background.gradientBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(seller.businessName)
                            .font(.headline)
                            .lineLimit(1)
                        
                        Spacer()

                        Button {
                            onToggleFavorite(seller.id)
                        } label: {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .foregroundColor(isFavorite ? AppColors.Accent.danger : AppColors.Text.primary)
                                .font(.title3)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isFavorite ? "Remover dos favoritos" : "Adicionar aos favoritos")

                        if seller.isOnline {
                            Circle()
                                .fill(AppColors.Accent.secondary)
                                .frame(width: 8, height: 8)
                        }
                    }
                    
                    if !seller.safeDescription.isEmpty {
                        Text(seller.safeDescription)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                            .lineLimit(2)
                    }
                    
                    // Rating
                    if seller.safeRating > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: AppIcons.Food.star)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.tertiary)
                            
                            Text(seller.formattedRating)
                                .font(.caption2)
                                .fontWeight(.semibold)
                            
                            Text("(\(seller.safeTotalReviews))")
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.disabled)
                        }
                    }
                }
            }
            
            // Informações adicionais
            HStack {
                Label {
                    Text(seller.isAvailableNow ? "Aberto agora" : "Fechado")
                        .font(.caption2)
                        .foregroundColor(seller.isAvailableNow ? AppColors.Accent.secondary : AppColors.Accent.danger)
                } icon: {
                    Image(systemName: AppIcons.TabBar.clock)
                        .font(.caption2)
                }
                
                Spacer()
                
                if let distance = seller.distance {
                    Label {
                        Text(String(format: "%.1f km", distance))
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.disabled)
                    } icon: {
                        Image(systemName: AppIcons.Location.currentLocation)
                            .font(.caption2)
                    }
                }
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
