//
//  CategoryButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(isSelected ? AppColors.Accent.tertiary : AppColors.SystemGray.gray6)
                .foregroundColor(isSelected ? AppColors.Accent.white : AppColors.Text.primary)
                .cornerRadius(10)
        }
    }
}
