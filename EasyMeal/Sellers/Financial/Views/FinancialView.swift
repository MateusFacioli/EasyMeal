//
//  FinancialView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/02/26.
//

import SwiftUI

struct FinancialView: View {
    @StateObject private var viewModel = SellerDashboardViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                summaryCardView
            }
            .padding()
        }
        .background(AppColors.Background.primary)
    }
    
    // MARK: - Summary
    private var summaryCardView: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Resumo do Dia")
                .font(.headline)
            HStack {
                SummaryItem(
                    title: "Faturamento",
                    value: viewModel.todayRevenue,
                    change: viewModel.revenueChange
                )
                Divider().frame(height: 40)
                SummaryItem(
                    title: "Novos Clientes",
                    value: "\(viewModel.newCustomers)",
                    change: viewModel.customersChange
                )
            }
            .padding()
            .background(AppColors.Background.secondary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
            
            HStack(spacing: 15) {
                StatusCard(
                    title: "Pedidos Hoje",
                    value: "\(viewModel.todayOrders)",
                    icon: AppIcons.TabBar.orders,
                    color: AppColors.Accent.primary
                )
                StatusCard(title: "Receita",
                           value: viewModel.todayRevenue,
                           icon: AppIcons.Payment.dollar,
                           color: AppColors.Accent.secondary
                )
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    FinancialView()
}
