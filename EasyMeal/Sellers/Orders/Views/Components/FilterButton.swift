//
//  FilterButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine

struct FilterButton: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                Text("\(count)")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(isSelected ? AppColors.Accent.primary : AppColors.Background.gradientGray)
                    .foregroundColor(isSelected ? AppColors.Accent.white : .primary)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.Background.gradientBlue : Color(.systemGray6))
            .cornerRadius(10)
        }
        .foregroundColor(isSelected ? AppColors.Accent.primary : .primary)
    }
}
