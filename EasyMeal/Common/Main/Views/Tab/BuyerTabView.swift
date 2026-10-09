//
//  BuyerTabView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct BuyerTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            BuyerHomeView()
                .tabItem {
                    Label("Descobrir", systemImage: AppIcons.TabBar.discover)
                }
                .tag(0)
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Favoritos",
                    subtitle: "Seus estabelecimentos favoritos",
                    icon: AppIcons.TabBar.favorites,
                    showShadow: true,
                    userType: .buyer
                )
                .padding(10)
                FavoritesView()
            }
                .tabItem {
                    Label("Favoritos", systemImage: AppIcons.TabBar.favorites)
                }
                .tag(1)
            VStack(spacing: 0) {
            PageToolbarView(
                title: "Pedidos",
                subtitle: "Visualize seus pedidos",
                icon: AppIcons.TabBar.clock,
                userType: .buyer
            )
            .padding(10)
            OrdersHistoryView()
            }
                .tabItem {
                    Label("Pedidos", systemImage: AppIcons.TabBar.clock)
                }
                .tag(2)
            VStack(spacing: 0) {
            PageToolbarView(
                title: "Perfil",
                subtitle: "Altere seus dados da conta",
                icon: AppIcons.TabBar.profile,
                userType: .buyer
            )
            .padding(10)
            BuyerProfileView()
            }
                .tabItem {
                    Label("Perfil", systemImage: AppIcons.TabBar.profile)
                }
                .tag(3)
        }
        .accentColor(AppColors.Accent.secondary)
    }
}
