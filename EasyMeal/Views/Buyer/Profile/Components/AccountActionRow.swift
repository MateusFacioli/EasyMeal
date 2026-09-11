//
//  AccountActionRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI


struct AccountActionRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(color)
                    .frame(width: 28)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.Text.primary)
                
                Spacer()
                
                Image(systemName: AppIcons.Misc.chevronRight)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }
}
