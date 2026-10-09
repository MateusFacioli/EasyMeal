//
//  AccountButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct AccountButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.Text.primary)
                
                Spacer()
                
                Image(systemName: AppIcons.Misc.chevronRight)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            .padding()
            .background(AppColors.Background.gradientGray)
            .cornerRadius(10)
        }
    }
}
