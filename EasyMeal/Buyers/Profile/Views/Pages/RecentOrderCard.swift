//
//  RecentOrderCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct RecentOrderCard: View {
    let order: OrderModel
    
    var body: some View {
        HStack(spacing: 14) {
            // Ícone do status
            ZStack {
                Circle()
                    .fill(order.status.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: order.status.icon)
                    .font(.subheadline)
                    .foregroundColor(order.status.color)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                Text(order.sellerName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("Pedido #\(order.id.suffix(6))")
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                
                Text(order.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(order.total.formatted(.currency(code: "BRL")))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(order.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(order.status.color.opacity(0.15))
                    .foregroundColor(order.status.color)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
