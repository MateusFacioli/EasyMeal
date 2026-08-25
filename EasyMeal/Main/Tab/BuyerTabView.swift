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
