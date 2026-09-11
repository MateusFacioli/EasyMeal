//
//  UserTypeCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct UserTypeCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.Text.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
            
            Spacer()
            
            Image(systemName: AppIcons.Misc.chevronRight)
                .foregroundColor(AppColors.Accent.disabled)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}
