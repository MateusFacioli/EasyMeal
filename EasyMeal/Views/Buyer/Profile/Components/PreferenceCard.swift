//
//  PreferenceCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct PreferenceCard: View {
    let title: String
    let value: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(AppColors.Accent.primary)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(AppColors.Text.primary)
                    Text(value)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                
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
