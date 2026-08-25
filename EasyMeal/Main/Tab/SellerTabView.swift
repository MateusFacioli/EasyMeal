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
