//
//  StatusBadge.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/06/26.
//

import SwiftUI


struct StatusBadge: View {
    let status: OrderStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.color.opacity(0.2))
            .foregroundColor(status.color)
            .cornerRadius(10)
    }
}
