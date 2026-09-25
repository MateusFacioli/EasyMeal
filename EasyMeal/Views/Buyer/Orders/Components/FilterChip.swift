//
//  FilterChip.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? AppColors.Accent.white : AppColors.Accent.primary)
                        .foregroundColor(isSelected ? AppColors.Accent.primary : AppColors.Accent.white)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.Accent.primary : AppColors.SystemGray.gray6)
            .foregroundColor(isSelected ? AppColors.Accent.white : AppColors.Text.primary)
            .cornerRadius(10)
        }
    }
}
