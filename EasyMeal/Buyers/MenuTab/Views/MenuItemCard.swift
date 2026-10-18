//
//  MenuItemCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct MenuItemCard: View {
    let item: MenuItem
    
    var body: some View {
        HStack(spacing: 15) {
            // Imagem do Produto
            if let firstImageURL = item.imageURLs.first,
               let url = URL(string: firstImageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    AppColors.Background.gradientGray
                }
                .frame(width: 80, height: 80)
                .cornerRadius(10)
            } else {
                Rectangle()
                    .fill(AppColors.Background.gradientGray)
                    .frame(width: 80, height: 80)
                    .cornerRadius(10)
                    .overlay(
                        Image(systemName: AppIcons.Communication.photoIcon)
                            .foregroundColor(AppColors.Accent.disabled)
                    )
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(item.description)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                    .lineLimit(2)
                
                HStack {
                    Text(item.formattedPrice)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.Accent.secondary)
                    
                    Spacer()
                    
                    Text("\(item.preparationTime) min")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(AppColors.Background.gradientOrange)
                        .foregroundColor(AppColors.Accent.tertiary)
                        .cornerRadius(10)
                }
            }
            
            Spacer()
            
            if item.isAvailable {
                Image(systemName: AppIcons.Misc.chevronRight)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            } else {
                Text("Indisponível")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppColors.Background.gradientRed)
                    .foregroundColor(AppColors.Accent.danger)
                    .cornerRadius(10)
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
