//
//  MainTabView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var hasAttemptedLoad = false

    var body: some View {
        Group {
            if !authViewModel.isAuthenticated {
                MainHomeView()
                    .environmentObject(authViewModel)
            } else if let user = authViewModel.currentUser {
                if user.isSeller {
                    SellerTabView()
                } else {
                    BuyerTabView()
                }
            } else {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Carregando seu perfil...")
                        .font(.headline)
                        .foregroundColor(.gray)
                    Text("Isso pode levar alguns segundos")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .onAppear {
                    if !hasAttemptedLoad {
                        hasAttemptedLoad = true
                        authViewModel.refreshCurrentUser()
                    }
                }
            }
        }
        .onAppear {
            if authViewModel.currentUser == nil && authViewModel.isAuthenticated {
                authViewModel.refreshCurrentUser()
            }
        }
    }
}

struct SellerTabView: View {
    @State private var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab) {
            SellerDashboardView()
                .tabItem {
                    Label("Início", systemImage: "house.fill")
                }
                .tag(0)
            
            FinancialView()
                .tabItem {
                    Label("Financeiro", systemImage: "dollarsign.circle")
                }
                .tag(1)
            
            OrdersView()
                .tabItem {
                    Label("Pedidos", systemImage: "cart.fill")
                }
                .tag(2)
            
            SellerProfileView()
                .tabItem {
                    Label("Perfil", systemImage: "person.fill")
                }
                .tag(3)
        }
        .accentColor(.blue)
    }
}

struct BuyerTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            BuyerHomeView()
                .tabItem {
                    Label("Descobrir", systemImage: "magnifyingglass")
                }
                .tag(0)
            
            FavoritesView()
                .tabItem {
                    Label("Favoritos", systemImage: "heart.fill")
                }
                .tag(1)
            
            OrdersHistoryView()
                .tabItem {
                    Label("Pedidos", systemImage: "clock.fill")
                }
                .tag(2)
            
            BuyerProfileView()
                .tabItem {
                    Label("Perfil", systemImage: "person.fill")
                }
                .tag(3)
        }
        .accentColor(.green)
    }
}
