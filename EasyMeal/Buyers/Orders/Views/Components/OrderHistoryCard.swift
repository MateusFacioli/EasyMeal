//
//  OrderHistoryCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct OrderHistoryCard: View {
    let order: OrderModel
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(order.sellerName ?? "Comerciante")
                        .font(.headline)
                    
                    Text("Pedido #\(order.id.prefix(8))")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(order.formattedTotal)
                        .font(.headline)
                    
                    Text(order.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
            }
            
            // Status e Timeline
            VStack(spacing: 8) {
                HStack {
                    Text(order.status.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor(for: order.status))
                        .foregroundColor(AppColors.Accent.white)
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    if order.status == .delivered {
                        Image(systemName: AppIcons.Navigation.checkmark)
                            .foregroundColor(AppColors.Accent.secondary)
                    }
                }
                
                // Timeline simplificado
                OrderTimeline(status: order.status)
            }
            
            // Resumo dos Itens
            if let firstItem = order.items.first {
                HStack {
                    Text("• \(firstItem.name)")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    if order.items.count > 1 {
                        Text("+ \(order.items.count - 1) mais")
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.primary)
                    }
                    
                    Spacer()
                    
                    if order.status == .delivered {
                        Button("Avaliar") {
                            // Navegar para avaliação
                        }
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColors.Background.gradientBlue)
                        .foregroundColor(AppColors.Accent.primary)
                        .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
