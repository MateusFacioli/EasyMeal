//
//  BuyerProfileView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI
import Combine

struct BuyerProfileView: View {
    @StateObject private var viewModel = BuyerProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var hasLoaded = false
    @State private var showImagePicker = false
    @State private var selectedProfileImage: UIImage?
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        let _ = print("🎨 BuyerProfileView renderizando - state: \(viewModel.state)")
        ScrollView {
            switch viewModel.state {
            case .loading:
                ProfileLoadingView(errorMessage: viewModel.errorMessage) {
                    hasLoaded = false
                    loadProfile()
                }
                
            case .loaded(let user):
                profileContent(user: user)
                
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
            toolbarContent
        }
        .sheet(isPresented: $showEditProfile, onDismiss: {
            hasLoaded = false
            loadProfile()
        }) {
            EditBuyerProfileView()
        }
        .sheet(isPresented: $showSettings) {
            BuyerSettingsView()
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
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button(action: { showEditProfile = true }) {
                    Label("Editar Perfil", systemImage: AppIcons.Navigation.editIcon)
                }
                Button(action: { showSettings = true }) {
                    Label("Configurações", systemImage: AppIcons.Navigation.settingsIcon)
                }
                Divider()
                Button(action: {
                    hasLoaded = false
                    loadProfile()
                }) {
                    Label("Atualizar", systemImage: AppIcons.Navigation.refresh)
                }
                Divider()
                Button(role: .destructive, action: { showLogoutAlert = true }) {
                    Label("Sair", systemImage: AppIcons.Navigation.logout)
                }
            } label: {
                Image(systemName: AppIcons.Navigation.menu)
                    .font(.title3)
                    .foregroundColor(AppColors.Text.primary)
            }
        }
    }
    
    // MARK: - Profile Content
    private func profileContent(user: UserModel) -> some View {
        VStack(spacing: 0) {
            ProfileHeaderSection(
                user: user,
                selectedImage: $selectedProfileImage,
                isUploadingImage: viewModel.isUploadingImage,
                onCameraTap: { showImagePicker = true }
            )
            
            ProfileStatisticsSection(
                totalOrders: viewModel.totalOrders,
                totalFavorites: viewModel.totalFavorites,
                totalRatings: viewModel.totalRatings
            )
            
            ProfilePersonalInfoSection(user: user)
            
            ProfilePreferencesSection(
                searchRadius: viewModel.searchRadius,
                notificationsEnabled: viewModel.notificationsEnabled,
                preferredPayment: viewModel.preferredPayment,
                onTap: { showEditProfile = true }
            )
            
            if !viewModel.recentOrders.isEmpty {
                ProfileRecentOrdersSection(orders: viewModel.recentOrders)
            }
            
            ProfileAccountActionsSection(
                onEditProfile: { showEditProfile = true },
                onSettings: { showSettings = true },
                onLogout: { showLogoutAlert = true },
                onDeleteAccount: { showDeleteAccountAlert = true }
            )
            
            ProfileFooterView()
        }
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
