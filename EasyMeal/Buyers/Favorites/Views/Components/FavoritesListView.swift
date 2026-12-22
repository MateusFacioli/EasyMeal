import SwiftUI

struct FavoritesListView: View {
    let sellers: [Seller]
    let onRemove: (String) -> Void

    @State private var selectedSeller: Seller?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach(sellers) { seller in
                    FavoriteSellerCard(
                        seller: seller,
                        isFavorite: true,
                        onRemove: { onRemove(seller.id) },
                        onTap: { selectedSeller = seller }
                    )
                    .contextMenu {
                        Button(role: .destructive) {
                            onRemove(seller.id)
                        } label: {
                            Label("Remover dos favoritos", systemImage: AppIcons.Food.heartSlash)
                        }
                    }
                }
            }
            .padding()
        }
        .sheet(item: $selectedSeller) { seller in
            SellerDetailView(seller: seller, buyerCoordinate: nil)
        }
    }
}
