//
//  ProfileRecentOrdersSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfileRecentOrdersSection: View {
    let orders: [OrderModel]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Pedidos Recentes", icon: AppIcons.TabBar.clock)
                
                Spacer()
                
                NavigationLink(destination: OrdersHistoryView()) {
                    HStack(spacing: 4) {
                        Text("Ver todos")
                            .font(.caption)
                        Image(systemName: AppIcons.Misc.chevronRight)
                            .font(.caption2)
                    }
                    .foregroundColor(.appAccent)
                }
            }
            
            VStack(spacing: 12) {
                ForEach(orders.prefix(3)) { order in
                    RecentOrderCard(order: order)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
