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
                // Card de Resumo
                summaryCardView
            }
        }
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
                SummaryItem(
                    title: "Novos Clientes",
                    value: "\(viewModel.newCustomers)",
                    change: viewModel.customersChange
                )
                
                Divider()
                    .frame(height: 40)
                
                StatusCard(
                    title: "Pedidos de hoje",
                    value: "\(viewModel.todayOrders)",
                    icon: "cart.fill",
                    color: .blue
                )
                StatusCard(
                    title: "Receita de hoje",
                    value: "\(viewModel.todayRevenue)",
                    icon: "dollarsign",
                    color: .orange
                )
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.1), radius: 5)
        }
        .padding(.horizontal)
    }

}

#Preview {
    FinancialView()
}
