//
//  MainHomeView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI
import Combine

struct MainHomeView: View {
    @StateObject private var sellerAuthVM = SellerAuthViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var navigateToSignup = false
    @State private var navigateToLogin = false
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated, let _ = authViewModel.currentUser {
                MainTabView()
                    .environmentObject(authViewModel)
            } else {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 10) {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .frame(width: 160, height: 160)
                        .shadow(color: AppColors.Accent.primary.opacity(0.16), radius: 12, y: 8)
                    Text("EasyMeal")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Conectando comerciantes e clientes")
                        .font(.subheadline)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                .padding(.top, 50)
                
                Spacer()
                
                VStack(spacing: 20) {
                    Text("Como você quer usar o app?")
                        .font(.headline)
                    
                    VStack(spacing: 15) {
                        Button(action: {
                            sellerAuthVM.userType = .seller
                            navigateToSignup = true
                        }) {
                            UserTypeCard(
                                icon: AppIcons.Business.store,
                                title: "Sou Comerciante",
                                subtitle: "Vendo alimentos ou bebidas",
                                color: AppColors.Accent.primary
                            )
                        }
                        
                        Button(action: {
                            sellerAuthVM.userType = .buyer
                            navigateToSignup = true
                        }) {
                            UserTypeCard(
                                icon: AppIcons.TabBar.profile,
                                title: "Sou Cliente",
                                subtitle: "Quero comprar alimentos",
                                color: AppColors.Accent.tertiary
                            )
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: {
                    navigateToLogin = true
                }) {
                    HStack {
                        Text("Já tem uma conta?")
                            .foregroundColor(AppColors.Accent.disabled)
                        Text("Entre aqui")
                            .foregroundColor(AppColors.Accent.primary)
                            .fontWeight(.semibold)
                   }
                    .font(.subheadline)
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            // Navegação para Cadastro
            .background(
                NavigationLink(
                    destination: SignupView()
                        .environmentObject(sellerAuthVM)
                        .environmentObject(authViewModel),
                    isActive: $navigateToSignup
                ) { EmptyView() }
            )
                // Navegação para Login
            .background(
                NavigationLink(
                    destination: LoginView()
                    .environmentObject(authViewModel),
                    isActive: $navigateToLogin
                ) { EmptyView() }
            )
        }
                .onAppear {
                    // Se já estiver autenticado, tenta hidratar o usuário
                    if authViewModel.isAuthenticated, authViewModel.currentUser == nil {
                        authViewModel.refreshCurrentUser()
                    }
                }
            }
        }
    }
}
