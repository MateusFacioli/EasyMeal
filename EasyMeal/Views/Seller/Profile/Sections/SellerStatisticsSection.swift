//
//  SellerStatisticsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//

import SwiftUI

struct SellerStatisticsSection: View {
    let totalSales: Int
    let totalReviews: Int
    let totalCustomers: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Estatísticas", icon: "chart.bar.fill")
            
            HStack(spacing: 12) {
                StatCard(title: "Vendas", value: "\(totalSales)", icon: "cart.fill", color: .green)
                StatCard(title: "Avaliações", value: "\(totalReviews)", icon: "star.fill", color: .orange)
                StatCard(title: "Clientes", value: "\(totalCustomers)", icon: "person.2.fill", color: .blue)
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
