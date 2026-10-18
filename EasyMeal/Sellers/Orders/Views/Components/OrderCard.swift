//
//  OrderCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine

struct OrderCard: View {
    let order: OrderModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Pedido #\(order.id.prefix(8))")
                        .font(.headline)
                    
                    Text(order.customerName)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(order.formattedTotal)
                        .font(.headline)
                    
                    Text(order.createdAt, style: .time)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
            }
            
            // Status
            HStack {
                Text(order.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(for: order.status))
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
                
                Spacer()
                
                Text("\(order.items.count) itens")
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            
            // Itens
            if let firstItem = order.items.first {
                Text("• \(firstItem.name)")
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                    .lineLimit(1)
                
                if order.items.count > 1 {
                    Text("+ \(order.items.count - 1) mais")
                        .font(.caption2)
                        .foregroundColor(AppColors.Accent.primary)
                }
            }
            
            // Método de Pagamento
            if let paymentMethod = order.paymentMethod {
                HStack {
                    Image(systemName: paymentIcon(for: paymentMethod))
                        .font(.caption2)
                    Text(paymentMethod)
                        .font(.caption)
                }
                .foregroundColor(AppColors.Accent.disabled)
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
    
    private func paymentIcon(for method: String) -> String {
        switch method.lowercased() {
        case "pix": return AppIcons.Business.qrCode
        case "cartão": return AppIcons.Payment.creditCardIcon
        case "dinheiro": return AppIcons.Payment.moneyIcon
        default: return AppIcons.Payment.creditCardIcon
        }
    }
}
