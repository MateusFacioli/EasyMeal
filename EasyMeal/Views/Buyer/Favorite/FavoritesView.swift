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
                .foregroundColor(AppColors.Accent.disabled)
            Spacer()
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: AppIcons.Food.heartSlashFill)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Background.gradientGray)
            
            Text("Nenhum favorito ainda")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(AppColors.Accent.disabled)
            
            Text("Explore vendedores e adicione aos favoritos\npara encontrá-los facilmente depois")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            NavigationLink(destination: BuyerHomeView()) {
                Text("Explorar Vendedores")
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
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
            Image(systemName: AppIcons.Status.warning)
                .font(.system(size: 50))
                .foregroundColor(AppColors.Accent.tertiary)
            Text(error)
                .font(.headline)
                .foregroundColor(AppColors.Accent.disabled)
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
                                    Label("Remover dos favoritos", systemImage: AppIcons.Food.heartSlash)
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
