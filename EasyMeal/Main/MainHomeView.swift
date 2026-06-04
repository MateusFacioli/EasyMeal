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
                        .shadow(color: Color.accentColor.opacity(0.16), radius: 12, y: 8)
//                        .font(.system(size: 60))
//                        .foregroundColor(.blue)
                    
                    Text("EasyMeal")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Conectando comerciantes e clientes")
                        .font(.subheadline)
                        .foregroundColor(.gray)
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
                                icon: "storefront.fill",
                                title: "Sou Comerciante",
                                subtitle: "Vendo alimentos ou bebidas",
                                color: .blue
                            )
                        }
                        
                        Button(action: {
                            sellerAuthVM.userType = .buyer
                            navigateToSignup = true
                        }) {
                            UserTypeCard(
                                icon: "person.fill",
                                title: "Sou Cliente",
                                subtitle: "Quero comprar alimentos",
                                color: .green
                            )
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                NavigationLink(destination: LoginView().environmentObject(authViewModel)) {
                    Text("Já tem uma conta? Entre aqui")
                        .foregroundColor(.blue)
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .background(
                NavigationLink(
                    destination: SignupView()
                        .environmentObject(sellerAuthVM)
                        .environmentObject(authViewModel),
                    isActive: $navigateToSignup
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
