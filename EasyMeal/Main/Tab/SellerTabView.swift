//
//  SellerTabView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct SellerTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Dashboard",
                    subtitle: "Visualize suas ações rápidas",
                    icon: "house.fill",
                    userType: .seller
                )
                .padding(10)
                SellerDashboardView()
            }
            .tabItem {
                Label("Início", systemImage: "house.fill")
            }
            .tag(0)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Financeiro",
                    subtitle: "Acompanhe suas vendas",
                    icon: "dollarsign.circle.fill",
                    userType: .seller
                )
                .padding(10)
                FinancialView()
            }
            .tabItem {
                Label("Financeiro", systemImage: "dollarsign.circle")
            }
            .tag(1)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Pedidos",
                    subtitle: "Gerencie seus pedidos",
                    icon: "cart.fill",
                    userType: .seller
                )
                .padding(10)
                OrdersView()
            }
            .tabItem {
                Label("Pedidos", systemImage: "cart.fill")
            }
            .tag(2)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Perfil",
                    subtitle: "Altere seus dados da conta",
                    icon: "person.fill",
                    userType: .seller
                )
                .padding(10)
                SellerProfileView()
            }
            .tabItem {
                Label("Perfil", systemImage: "person.fill")
            }
            .tag(3)
        }
        .accentColor(.blue)
    }
}
