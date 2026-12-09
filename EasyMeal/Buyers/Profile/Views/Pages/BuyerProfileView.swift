//
//  BuyerProfileView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct BuyerProfileView: View {
    @StateObject private var viewModel = BuyerProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var hasLoaded = false
    @State private var showImagePicker = false
    @State private var selectedProfileImage: UIImage?
    
    var body: some View {
        ScrollView {
            switch viewModel.state {
            case .loading:
                ProfileLoadingView(errorMessage: viewModel.errorMessage) {
                    hasLoaded = false
                    loadProfile()
                }
                
            case .loaded(let user):
                BuyerProfileContent(
                    user: user,
                    totalOrders: viewModel.totalOrders,
                    totalFavorites: viewModel.totalFavorites,
                    totalRatings: viewModel.totalRatings,
                    searchRadius: viewModel.searchRadius,
                    notificationsEnabled: viewModel.notificationsEnabled,
                    preferredPayment: viewModel.preferredPayment,
                    recentOrders: viewModel.recentOrders,
                    selectedImage: $selectedProfileImage,
                    isUploadingImage: viewModel.isUploadingImage,
                    onCameraTap: { showImagePicker = true },
                    onEditProfile: { showEditProfile = true },
                    onLogout: { showLogoutAlert = true },
                    onDeleteAccount: { showDeleteAccountAlert = true }
                )
                
            case .error(let message):
                ProfileErrorView(message: message) {
                    hasLoaded = false
                    loadProfile()
                }
                
            case .empty:
                ProfileErrorView(message: "Nenhum dado encontrado") {
                    hasLoaded = false
                    loadProfile()
                }
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Perfil")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            BuyerProfileToolbar(
                onEditProfile: { showEditProfile = true },
                onRefresh: refreshProfile,
                onLogout: { showLogoutAlert = true }
            )
        }
        .sheet(isPresented: $showEditProfile, onDismiss: {
            hasLoaded = false
            loadProfile()
        }) {
            EditBuyerProfileView()
        }
        .alert("Sair da Conta", isPresented: $showLogoutAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Sair", role: .destructive) {
                withAnimation { authViewModel.signOut() }
            }
        } message: {
            Text("Tem certeza que deseja sair da sua conta?")
        }
        .alert("Excluir Conta", isPresented: $showDeleteAccountAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Excluir Permanentemente", role: .destructive) {
                authViewModel.deleteAccount()
            }
        } message: {
            Text("Esta ação não pode ser desfeita. Todos os seus dados, pedidos e avaliações serão permanentemente excluídos.")
        }
        .onAppear {
            if !hasLoaded { loadProfile() }
        }
        .onChange(of: authViewModel.isAuthenticated) { isAuthenticated in
            if !isAuthenticated { hasLoaded = false }
        }
        .onReceive(NotificationCenter.default.publisher(for: .refreshBuyerProfile)) { _ in
            hasLoaded = false
            loadProfile()
        }
        .refreshable {
            hasLoaded = false
            loadProfile()
        }
    }
    
    // MARK: - Actions
    private func refreshProfile() {
        hasLoaded = false
        loadProfile()
    }
    
    // MARK: - Actions
    private func loadProfile() {
        guard let userId = authViewModel.currentUser?.id else { return }
        hasLoaded = true
        viewModel.loadBuyerProfile(userId: userId)
    }
}

// MARK: - Preview
#if DEBUG
struct BuyerProfileView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Preview: Perfil Carregado
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.preview)
            }
            .previewDisplayName("✅ Carregado")
            
            // Preview: Carregando
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.previewLoading)
            }
            .previewDisplayName("⏳ Loading")
            
            // Preview: Erro
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.previewError)
            }
            .previewDisplayName("❌ Erro")
            
            // Preview: Não Autenticado
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.previewNotAuthenticated)
            }
            .previewDisplayName("🔒 Não Autenticado")
            
            // Preview: Dark Mode
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.preview)
            }
            .preferredColorScheme(.dark)
            .previewDisplayName("🌙 Modo Escuro")
            
            // Preview: iPhone SE (tela pequena)
            NavigationView {
                BuyerProfileView()
                    .environmentObject(AuthViewModel.preview)
            }
            .previewDevice("iPhone SE (3rd generation)")
            .previewDisplayName("📱 iPhone SE")
        }
    }
}
#endif
