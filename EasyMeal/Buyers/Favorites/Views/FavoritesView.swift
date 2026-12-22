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
                        FavoritesLoadingView()
                    } else if viewModel.isEmpty {
                        FavoritesEmptyView()
                    } else if let error = viewModel.errorMessage {
                        FavoritesErrorView(message: error, onRetry: retryLoading)
                    } else {
                        FavoritesListView(
                            sellers: viewModel.favoriteSellers,
                            onRemove: viewModel.removeFromFavorites
                        )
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
            .onReceive(NotificationCenter.default.publisher(for: .refreshBuyerProfile)) { _ in
                hasLoaded = false
                loadFavorites()
            }
        }
    }
    
    // MARK: - Actions
    private func retryLoading() {
        hasLoaded = false
        loadFavorites()
    }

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
