//
//  FavoriteSellerCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine

struct FavoriteSellerCard: View {
    let seller: Seller
    let isFavorite: Bool
    @State private var showingRemoveAlert = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // Imagem
            ZStack(alignment: .topTrailing) {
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
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: AppIcons.Business.storeCircle)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                        .foregroundColor(AppColors.Accent.primary)
                        .background(AppColors.Background.gradientBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                // Status Online
                if seller.isOnline {
                    Circle()
                        .fill(AppColors.Accent.secondary)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(AppColors.Accent.white, lineWidth: 2)
                        )
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(seller.businessName)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Button(action: { showingRemoveAlert = true }) {
                        Image(systemName: AppIcons.TabBar.favorites)
                    }
                    .buttonStyle(.plain)
                }
                
                if !seller.safeDescription.isEmpty {
                    Text(seller.safeDescription)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .lineLimit(2)
                }
                
                // Informações
                HStack(spacing: 15) {
                    if seller.safeRating > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: AppIcons.Food.star)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.tertiary)
                            
                            Text(seller.formattedRating)
                                .font(.caption2)
                                .fontWeight(.semibold)
                        }
                    }
                    
                    if let distance = seller.distance {
                        HStack(spacing: 2) {
                            Image(systemName: AppIcons.Location.currentLocation)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.disabled)
                            
                            Text(String(format: "%.1f km", distance))
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.disabled)
                        }
                    }
                }
                
                // Status de Disponibilidade
                HStack {
                    Image(systemName: seller.isAvailableNow ? AppIcons.Navigation.checkmark : AppIcons.Navigation.close)
                        .font(.caption2)
                        .foregroundColor(seller.isAvailableNow ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    
                    Text(seller.isAvailableNow ? "Disponível agora" : "Indisponível")
                        .font(.caption2)
                        .foregroundColor(seller.isAvailableNow ? AppColors.Accent.secondary : AppColors.Accent.danger)
                }
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        .alert("Remover dos Favoritos", isPresented: $showingRemoveAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Remover", role: .destructive) {
                //MARK: TODO MATT  Ação de remover será gerenciada pelo parent
            }
        } message: {
            Text("Deseja remover \(seller.businessName) dos seus favoritos?")
        }
    }
}
