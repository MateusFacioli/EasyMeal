//
//  FavoritesView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct FavoritesView: View {
    @StateObject private var viewModel = FavoritesViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var hasLoaded = false
    
    var body: some View {
        VStack(spacing: 0) {
                PageToolbarView(
                    title: "Favoritos",
                    subtitle: "Seus estabelecimentos favoritos",
                    icon: "heart.fill",
                    showShadow: true,
                    userType: .buyer
                )
                .padding(10)
                
                Group {
                    if viewModel.isLoading {
                        loadingView
                    } else if viewModel.isEmpty {
                        emptyStateView
                    } else if let error = viewModel.errorMessage {
                        errorView(error: error)
                    } else {
                        favoritesListView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            .onAppear {
                if !hasLoaded || authViewModel.currentUser != nil {
                    loadFavorites()
                }
            }
            .onChange(of: authViewModel.isAuthenticated) { isAuthenticated in
                if isAuthenticated && authViewModel.currentUser != nil {
                    hasLoaded = false
                    loadFavorites()
                }
            }
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView("Carregando favoritos...")
                .scaleEffect(1.2)
            Text("Buscando seus vendedores favoritos")
                .font(.caption)
                .foregroundColor(.gray)
            Spacer()
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Nenhum favorito ainda")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.gray)
            
            Text("Explore vendedores e adicione aos favoritos\npara encontrá-los facilmente depois")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            NavigationLink(destination: BuyerHomeView()) {
                Text("Explorar Vendedores")
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
            
            Spacer()
        }
    }
    
    // MARK: - Error View
    private func errorView(error: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text(error)
                .font(.headline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Tentar novamente") {
                hasLoaded = false
                loadFavorites()
            }
            .buttonStyle(.bordered)
            Spacer()
        }
    }
    
    // MARK: - Favorites List
    private var favoritesListView: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach(viewModel.favoriteSellers) { seller in
                    NavigationLink(destination: SellerDetailView(seller: seller, buyerCoordinate: nil)) {
                        SellerCardView(seller: seller)
                            .contextMenu {
                                Button(role: .destructive) {
                                    viewModel.removeFromFavorites(sellerId: seller.id)
                                } label: {
                                    Label("Remover dos favoritos", systemImage: "heart.slash")
                                }
                            }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Actions
    private func loadFavorites() {
        guard !hasLoaded else { return }
        hasLoaded = true
        viewModel.loadFavoriteSellers()
    }
}

#Preview {
    FavoritesView()
        .environmentObject(AuthViewModel.preview)
}
