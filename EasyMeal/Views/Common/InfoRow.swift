//
//  InfoRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct InfoRow: View {
    let icon: String?
    let title: String
    let value: String
    let color: Color?
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon ?? "")
                .font(.body)
                .foregroundColor(color ?? AppColors.Accent.tertiary)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
