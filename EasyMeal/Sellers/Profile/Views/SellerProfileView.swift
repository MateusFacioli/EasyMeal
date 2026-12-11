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
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var showLocationSetup = false
    @State private var showWeeklySchedule = false
    @State private var hasLoaded = false
    
    var body: some View {
        ScrollView {
            switch viewModel.state {
            case .loading:
                ProfileLoadingView(errorMessage: viewModel.errorMessage, onRetry: refreshProfile)
            case .loaded:
                SellerProfileContent(
                    viewModel: viewModel,
                    onEditProfile: { showEditProfile = true },
                    onLocationSetup: { showLocationSetup = true },
                    onScheduleSetup: { showWeeklySchedule = true },
                    onLogout: { showLogoutAlert = true },
                    onDeleteAccount: { showDeleteAccountAlert = true }
                )
            case .error(let message):
                ProfileErrorView(message: message, onRetry: refreshProfile)
            case .empty:
                ProfileErrorView(message: "Nenhum dado encontrado", onRetry: refreshProfile)
            }
        }
        .background(Color.appBackground)
        .alert("Não foi possível ficar online", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { isPresented in
                if !isPresented { viewModel.errorMessage = nil }
            }
        )) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "Verifique a localização e tente novamente.")
        }
        .navigationTitle("Perfil")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            SellerProfileToolbar(
                onEdit: { showEditProfile = true },
                onRefresh: refreshProfile,
                onLogout: { showLogoutAlert = true }
            )
        }
        .sheet(isPresented: $showEditProfile, onDismiss: refreshProfile) {
            EditSellerProfileView()
        }
        .sheet(isPresented: $showLocationSetup, onDismiss: refreshProfile) {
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
        .refreshable(action: refreshProfile)
    }

    private func refreshProfile() {
        hasLoaded = false
        loadProfile()
    }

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
