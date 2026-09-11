//
//  InfoRowView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct InfoRowView: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AppColors.Accent.primary)
                .frame(width: 24)
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}
