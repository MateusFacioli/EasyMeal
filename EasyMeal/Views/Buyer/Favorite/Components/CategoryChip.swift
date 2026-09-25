//
//  CategoryChip.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct CategoryChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                Text("\(count)")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isSelected ? AppColors.Accent.white : AppColors.Background.gradientGray)
                    .foregroundColor(isSelected ? AppColors.Accent.primary : AppColors.Accent.disabled)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.Accent.primary :AppColors.SystemGray.gray6)
            .foregroundColor(isSelected ? AppColors.Accent.white : AppColors.Text.primary)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? AppColors.Accent.primary : AppColors.Accent.noColor, lineWidth: 1)
            )
        }
    }
}
