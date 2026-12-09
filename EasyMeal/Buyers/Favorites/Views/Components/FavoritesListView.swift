//
//  FavoritesListView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct FavoritesListView: View {
    let sellers: [Seller]
    let onRemove: (String) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach(sellers) { seller in
                    NavigationLink(destination: SellerDetailView(seller: seller, buyerCoordinate: nil)) {
                        SellerCardView(seller: seller)
                            .contextMenu {
                                Button(role: .destructive) {
                                    onRemove(seller.id)
                                } label: {
                                    Label("Remover dos favoritos", systemImage: AppIcons.Food.heartSlash)
                                }
                            }
                    }
                }
            }
            .padding()
        }
    }
}
