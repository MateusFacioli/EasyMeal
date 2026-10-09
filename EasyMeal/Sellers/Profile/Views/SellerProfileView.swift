//
//  SellerProfileView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import FirebaseAuth

struct SellerProfileView: View {
    @StateObject private var viewModel = SellerProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var showLocationSetup = false
    @State private var showWeeklySchedule = false
    @State private var hasLoaded = false
    
    var body: some View {
        ScrollView {
            switch viewModel.state {
            case .loading:
                ProfileLoadingView(errorMessage: viewModel.errorMessage) {
                    hasLoaded = false
                    loadProfile()
                }
                
            case .loaded:
                sellerProfileContent
                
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
            EditSellerProfileView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showLocationSetup, onDismiss: {
            hasLoaded = false
            loadProfile()
        }) {
            LocationSetupView()
        }
        .sheet(isPresented: $showWeeklySchedule) {
            WeeklyScheduleView()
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
            Text("Esta ação não pode ser desfeita. Todos os seus dados, pedidos, avaliações e horários serão permanentemente excluídos.")
        }
        .onAppear {
            if !hasLoaded { loadProfile() }
        }
        .onChange(of: authViewModel.isAuthenticated) { isAuthenticated in
            if !isAuthenticated { hasLoaded = false }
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
    private var sellerProfileContent: some View {
        VStack(spacing: 0) {
            // Header com foto e status
            SellerProfileHeaderSection(
                seller: viewModel.seller,
                user: viewModel.user,
                isOnline: $viewModel.isOnline,
                onEditTap: { showEditProfile = true },
                onOnlineToggle: { newValue in
                    viewModel.updateOnlineStatus(newValue)
                }
            )
            
            // Estatísticas
            SellerStatisticsSection(
                totalSales: viewModel.totalSales,
                totalReviews: viewModel.seller?.totalReviews ?? 0,
                totalCustomers: viewModel.totalCustomers
            )
            
            // Informações do Negócio
            SellerInfoSection(
                seller: viewModel.seller,
                onEditProfile: { showEditProfile = true },
                onLocationSetup: { showLocationSetup = true },
                onScheduleSetup: { showWeeklySchedule = true }
            )
            
            // Configurações
            SellerSettingsSection(
                onEditProfile: { showEditProfile = true },
                onSettings: { showSettings = true }
            )
            
            // Ações da conta
            SellerAccountActionsSection(
                onLogout: { showLogoutAlert = true },
                onDeleteAccount: { showDeleteAccountAlert = true }
            )
            
            ProfileFooterView()
        }
    }
    
    // MARK: - Actions
    private func loadProfile() {
        guard let userId = authViewModel.currentUser?.id ?? FirebaseService.shared.currentUser?.uid else { return }
        hasLoaded = true
        viewModel.loadSellerProfile(userId: userId)
    }
}

#Preview {
    NavigationView {
        SellerProfileView()
            .environmentObject(AuthViewModel.preview)
    }
}
