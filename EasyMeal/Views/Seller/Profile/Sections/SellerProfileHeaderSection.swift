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
    @Binding var isOnline: Bool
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
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .background(Circle().fill(Color.blue))
                }
            }
            
            VStack(spacing: 5) {
                Text(seller?.businessName ?? user?.name ?? "Seu Negócio")
                    .font(.title2).fontWeight(.bold)
                Text(user?.email ?? "email@exemplo.com")
                    .font(.caption).foregroundColor(.gray)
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
        Image(systemName: "storefront.circle.fill")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 100, height: 100)
            .foregroundColor(.blue)
            .background(Circle().fill(Color.blue.opacity(0.1)))
    }
    
    private var ratingBadge: some View {
        HStack(spacing: 5) {
            Image(systemName: "star.fill").font(.caption).foregroundColor(.orange)
            Text(seller?.formattedRating ?? "0.0")
                .font(.caption).fontWeight(.semibold)
            Text("(\(seller?.totalReviews ?? 0) avaliações)")
                .font(.caption2).foregroundColor(.gray)
        }
    }
    
    private var onlineStatusToggle: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: isOnline ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(isOnline ? .green : .red)
                Text("Status do Negócio").font(.headline)
                Spacer()
                Toggle("", isOn: $isOnline)
                    .labelsHidden()
                    .onChange(of: isOnline) { newValue in
                        onOnlineToggle(newValue)
                    }
            }
            
            Text(isOnline
                 ? "Seu negócio está visível para clientes próximos"
                 : "Seu negócio não está visível para clientes")
                .font(.caption)
                .foregroundColor(isOnline ? .green : .red)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}
