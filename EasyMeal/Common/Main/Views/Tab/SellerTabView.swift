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
                    title: "Tela inicial",
                    subtitle: "Visualize suas ações rápidas",
                    icon: AppIcons.TabBar.dashboard,
                    userType: .seller
                )
                .padding(10)
                SellerDashboardView()
            }
            .tabItem {
                Label("Início", systemImage: AppIcons.TabBar.dashboard)
            }
            .tag(0)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Financeiro",
                    subtitle: "Acompanhe suas vendas",
                    icon: AppIcons.TabBar.financial,
                    userType: .seller
                )
                .padding(10)
                FinancialView()
            }
            .tabItem {
                Label("Financeiro", systemImage: AppIcons.TabBar.financial)
            }
            .tag(1)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Pedidos",
                    subtitle: "Gerencie seus pedidos",
                    icon: AppIcons.TabBar.orders,
                    userType: .seller
                )
                .padding(10)
                OrdersView()
            }
            .tabItem {
                Label("Pedidos", systemImage: AppIcons.TabBar.orders)
            }
            .tag(2)
            
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Perfil",
                    subtitle: "Altere seus dados da conta",
                    icon: AppIcons.TabBar.profile,
                    userType: .seller
                )
                .padding(10)
                SellerProfileView()
            }
            .tabItem {
                Label("Perfil", systemImage: AppIcons.TabBar.profile)
            }
            .tag(3)
        }
        .accentColor(AppColors.Accent.primary)
    }
}
