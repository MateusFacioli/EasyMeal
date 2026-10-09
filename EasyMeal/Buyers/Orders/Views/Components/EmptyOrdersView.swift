//
//  EmptyOrdersView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct EmptyOrdersView: View {
    let filter: OrderHistoryFilter
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: AppIcons.TabBar.ordersIcon)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Accent.disabled)
            
            switch filter {
            case .all:
                VStack(spacing: 10) {
                    Text("Nenhum pedido ainda")
                        .font(.headline)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text("Faça seu primeiro pedido!")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
            case .pending:
                Text("Nenhum pedido em andamento")
                    .font(.headline)
                    .foregroundColor(AppColors.Accent.disabled)
            case .completed:
                Text("Nenhum pedido concluído")
                    .font(.headline)
                    .foregroundColor(AppColors.Accent.disabled)
            case .cancelled:
                Text("Nenhum pedido cancelado")
                    .font(.headline)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            
            NavigationLink(destination: BuyerHomeView()) {
                Text("Fazer Pedido")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
        }
        .frame(maxHeight: .infinity)
    }
}
