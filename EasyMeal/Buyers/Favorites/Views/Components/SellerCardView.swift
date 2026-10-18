//
//  SellerCardView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/06/26.
//

import SwiftUI
import Combine

struct SellerCardView: View {
    let seller: Seller
    
    var body: some View {
        HStack(spacing: 15) {
            // Imagem do vendedor
            if let imageURL = seller.profileImageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: AppIcons.Business.store)
                        .font(.title)
                        .foregroundColor(AppColors.Accent.primary)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(AppColors.Background.gradientBlue)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: AppIcons.Business.store)
                            .foregroundColor(AppColors.Accent.primary)
                    )
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(seller.businessName)
                    .font(.headline)
                Text(seller.safeDescription)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                    .lineLimit(2)
                
                HStack(spacing: 5) {
                    Image(systemName: AppIcons.Food.star)
                        .font(.caption2)
                        .foregroundColor(AppColors.Accent.warning)
                    Text(seller.formattedRating)
                        .font(.caption)
                        .fontWeight(.medium)
                    
                    Text("•")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text(seller.isOnline ? "Online" : "Offline")
                        .font(.caption)
                        .foregroundColor(seller.isOnline ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                }
            }
            
            Spacer()
            
            Image(systemName: AppIcons.TabBar.favorites)
                .font(.title3)
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
