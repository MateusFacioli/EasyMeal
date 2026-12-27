//
//  FavoriteSellerCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine
import FirebaseDatabase

private final class FavoriteSellerStatusMonitor: ObservableObject {
    @Published var isOnline: Bool

    private let reference: DatabaseReference
    private var handle: DatabaseHandle?

    init(sellerId: String, initialValue: Bool) {
        isOnline = initialValue
        reference = FirebaseService.shared.database
            .reference()
            .child(SellerRepository.configsPath(userId: sellerId))
            .child("isOnline")

        handle = reference.observe(.value) { [weak self] snapshot, _ in
            let value: Bool

            if let boolValue = snapshot.value as? Bool {
                value = boolValue
            } else if let numberValue = snapshot.value as? NSNumber {
                value = numberValue.boolValue
            } else if let stringValue = snapshot.value as? String {
                value = ["true", "1", "yes"].contains(stringValue.lowercased())
            } else {
                value = false
            }

            DispatchQueue.main.async {
                self?.isOnline = value
            }
        }
    }

    deinit {
        if let handle {
            reference.removeObserver(withHandle: handle)
        }
    }
}

struct FavoriteSellerCard: View {
    let seller: Seller
    let isFavorite: Bool
    let onRemove: () -> Void
    let onTap: () -> Void

    @StateObject private var statusMonitor: FavoriteSellerStatusMonitor

    init(
        seller: Seller,
        isFavorite: Bool,
        onRemove: @escaping () -> Void,
        onTap: @escaping () -> Void
    ) {
        self.seller = seller
        self.isFavorite = isFavorite
        self.onRemove = onRemove
        self.onTap = onTap
        _statusMonitor = StateObject(
            wrappedValue: FavoriteSellerStatusMonitor(
                sellerId: seller.id,
                initialValue: seller.isOnline
            )
        )
    }
    
    private var isOpenNow: Bool {
        statusMonitor.isOnline
    }
    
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
                
                // Status de conexão
                Circle()
                    .fill(seller.isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(AppColors.Accent.white, lineWidth: 2)
                    )
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(seller.businessName)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Button(action: onRemove) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(isFavorite ? AppColors.Accent.danger : AppColors.Text.primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isFavorite ? "Remover dos favoritos" : "Adicionar aos favoritos")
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
                
                // Status de conexão e disponibilidade
                HStack(spacing: 8) {
                    Image(systemName: isOpenNow ? AppIcons.Navigation.checkmark : AppIcons.Navigation.close)
                        .font(.caption2)
                        .foregroundColor(isOpenNow ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    
                    Text(isOpenNow ? "Aberto agora" : "Fechado agora")
                        .font(.caption2)
                        .foregroundColor(isOpenNow ? AppColors.Accent.secondary : AppColors.Accent.danger)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
