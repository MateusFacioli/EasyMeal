//
//  PreferenceRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI

struct PreferenceRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(color)
                .frame(width: 28)
            
            Text(title)
                .font(.subheadline)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(AppColors.Text.secondary)
                .fontWeight(.medium)
            
            Image(systemName: AppIcons.Misc.chevronRight)
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
