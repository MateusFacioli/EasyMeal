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
            SectionHeader(title: "Estatísticas", icon: AppIcons.Business.chartBar)
            
            HStack(spacing: 12) {
                StatCard(title: "Vendas", value: "\(totalSales)", icon: AppIcons.TabBar.orders, color: AppColors.Accent.secondary)
                StatCard(title: "Avaliações", value: "\(totalReviews)", icon: AppIcons.Food.star, color: AppColors.Accent.tertiary)
                StatCard(title: "Clientes", value: "\(totalCustomers)", icon: AppIcons.Business.clients, color: AppColors.Accent.primary)
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
