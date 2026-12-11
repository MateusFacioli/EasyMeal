//
//  SellerProfileHeaderSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//

import SwiftUI

struct SellerProfileHeaderSection: View {
    let seller: Seller?
    let user: UserModel?
    let isOnline: Bool
    let isUpdating: Bool
    let onEditTap: () -> Void
    let onOnlineToggle: (Bool) -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            ZStack(alignment: .bottomTrailing) {
                if let profileImageURL = seller?.profileImageURL,
                   let url = URL(string: profileImageURL) {
                    AsyncImage(url: url) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        defaultAvatar
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                } else {
                    defaultAvatar
                }
                
                Button(action: onEditTap) {
                    Image(systemName: AppIcons.Navigation.edit)
                        .font(.title2)
                        .foregroundColor(AppColors.Accent.white)
                        .background(Circle().fill(AppColors.Accent.primary))
                }
            }
            
            VStack(spacing: 5) {
                Text(seller?.businessName ?? user?.name ?? "Seu Negócio")
                    .font(.title2).fontWeight(.bold)
                Text(user?.email ?? "email@exemplo.com")
                    .font(.caption).foregroundColor(AppColors.Accent.disabled)
            }
            
            if let rating = seller?.rating, rating > 0 {
                ratingBadge
            }
            
            // Status Online
            onlineStatusToggle
        }
        .padding(.top)
        .padding(.horizontal)
    }
    
    private var defaultAvatar: some View {
        Image(systemName: AppIcons.Business.storeCircle)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 100, height: 100)
            .foregroundColor(AppColors.Accent.primary)
            .background(Circle().fill(AppColors.Background.gradientBlue))
    }
    
    private var ratingBadge: some View {
        HStack(spacing: 5) {
            Image(systemName: AppIcons.Food.star).font(.caption).foregroundColor(AppColors.Accent.tertiary)
            Text(seller?.formattedRating ?? "0.0")
                .font(.caption).fontWeight(.semibold)
            Text("(\(seller?.totalReviews ?? 0) avaliações)")
                .font(.caption2).foregroundColor(AppColors.Accent.disabled)
        }
    }
    
    private var onlineStatusToggle: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: isOnline ? AppIcons.Navigation.checkmark : AppIcons.Navigation.close)
                    .foregroundColor(isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                Text("Status do Negócio").font(.headline)
                Spacer()
                Toggle("", isOn: Binding(
                    get: { isOnline },
                    set: { onOnlineToggle($0) }
                ))
                .labelsHidden()
                .disabled(isUpdating)
            }
            
            Text(isOnline
                 ? "Seu negócio está visível para clientes próximos"
                 : "Seu negócio não está visível para clientes")
                .font(.caption)
                .foregroundColor(isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
        }
        .padding()
        .background(AppColors.Background.primary)
        .cornerRadius(1)
    }
}
