//
//  OrderRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct OrderRow: View {
    let order: OrderPreview
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("#\(order.id.prefix(8))")
                    .font(.caption)
                    .fontWeight(.medium)
                
                Text(order.customerName)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                
                Text(order.createdAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(order.formattedTotal)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                //StatusBadge(status: order.status)
                Text(order.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(statusColor(for: order.status))
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
        }
        .padding()
        .background(AppColors.SystemGray.gray6)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
