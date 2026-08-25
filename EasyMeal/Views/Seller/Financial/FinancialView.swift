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
        .background(Color(.systemGroupedBackground))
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
            .background(Color(.systemBackground))
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.1), radius: 5)
            
            HStack(spacing: 15) {
                StatusCard(
                    title: "Pedidos Hoje",
                    value: "\(viewModel.todayOrders)",
                    icon: "cart.fill",
                    color: .blue
                )
                StatusCard(title: "Receita",
                           value: viewModel.todayRevenue,
                           icon: "dollarsign.circle.fill",
                           color: .green
                )
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    FinancialView()
}
