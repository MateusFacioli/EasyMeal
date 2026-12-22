//
//  BuyerHomeSellersList.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct BuyerHomeSellersList: View {
    let sellers: [Seller]
    let isLoading: Bool
    let favoriteSellerIds: Set<String>
    let onSellerTap: (Seller) -> Void
    let onToggleFavorite: (String) -> Void

    var body: some View {
        Group {
            if !sellers.isEmpty && !isLoading {
                sellersContent
            } else if isLoading {
                loadingContent
            } else {
                emptyContent
            }
        }
    }

    private var sellersContent: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(sellers) { seller in
                    SellerCard(
                        seller: seller,
                        isFavorite: favoriteSellerIds.contains(seller.id),
                        onToggleFavorite: onToggleFavorite
                    )
                        .onTapGesture {
                            onSellerTap(seller)
                        }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .frame(maxHeight: 300)
        .background(listBackground)
    }

    private var loadingContent: some View {
        HStack {
            Spacer()
            ProgressView("Buscando comerciantes...")
            Spacer()
        }
        .padding()
        .background(listBackground)
        .padding(.bottom, 80)
    }

    private var emptyContent: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Image(systemName: AppIcons.Business.store)
                    .font(.title)
                    .foregroundColor(AppColors.Accent.disabled)
                Text("Nenhum comércio online por perto")
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                Text("Aumente o raio de busca ou volte mais tarde")
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            .padding()
            Spacer()
        }
        .background(listBackground)
        .padding(.bottom, 80)
    }

    private var listBackground: some View {
        AppColors.Background.secondary
            .opacity(0.95)
            .cornerRadius(10, corners: [.topLeft, .topRight])
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
