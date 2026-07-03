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
        NavigationView {
            Group {
                if viewModel.isLoading {
                    VStack(spacing: 16) {
                        ProgressView("Carregando favoritos...")
                            .scaleEffect(1.2)
                        Text("Buscando seus vendedores favoritos")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                } else if viewModel.isEmpty {
                    VStack(spacing: 20) {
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
                    }
                    .padding(.top, -50)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(error)
                            .font(.headline)
                            .foregroundColor(.gray)
                        Button("Tentar novamente") {
                            hasLoaded = false
                            loadFavorites()
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    // Lista de favoritos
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
            }
            .navigationTitle("Favoritos")
        }
        .onAppear {
            if !hasLoaded || authViewModel.currentUser != nil {
                loadFavorites()
            }
        }
        .onChange(of: authViewModel.currentUser) { user in
            if user != nil {
                hasLoaded = false
                loadFavorites()
            }
        }
    }
    
    private func loadFavorites() {
        guard !hasLoaded else { return }
        hasLoaded = true
        viewModel.loadFavoriteSellers()
    }
}
