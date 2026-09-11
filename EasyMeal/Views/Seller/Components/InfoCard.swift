//
//  InfoCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct InfoCard: View {
    let icon: String
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(AppColors.Accent.primary)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text(value)
                        .font(.body)
                        .foregroundColor(AppColors.Text.primary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: AppIcons.Misc.chevronRight)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            .padding()
            .background(AppColors.SystemGray.gray6)
            .cornerRadius(10)
        }
    }
}
