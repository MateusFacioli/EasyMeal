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
                    Label("Descobrir", systemImage: "magnifyingglass")
                }
                .tag(0)
            VStack(spacing: 0) {
                PageToolbarView(
                    title: "Favoritos",
                    subtitle: "Seus estabelecimentos favoritos",
                    icon: "heart.fill",
                    showShadow: true,
                    userType: .buyer
                )
                .padding(10)
                FavoritesView()
            }
                .tabItem {
                    Label("Favoritos", systemImage: "heart.fill")
                }
                .tag(1)
            VStack(spacing: 0) {
            PageToolbarView(
                title: "Pedidos",
                subtitle: "Visualize seus pedidos",
                icon: "clock.fill",
                userType: .buyer
            )
            .padding(10)
            OrdersHistoryView()
            }
                .tabItem {
                    Label("Pedidos", systemImage: "clock.fill")
                }
                .tag(2)
            VStack(spacing: 0) {
            PageToolbarView(
                title: "Perfil",
                subtitle: "Altere seus dados da conta",
                icon: "person.fill",
                userType: .buyer
            )
            .padding(10)
            BuyerProfileView()
            }
                .tabItem {
                    Label("Perfil", systemImage: "person.fill")
                }
                .tag(3)
        }
        .accentColor(.green)
    }
}
