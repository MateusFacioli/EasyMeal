//
//  InfoCardRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct InfoCardRow: View {
    let icon: String
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .foregroundColor(AppColors.Accent.primary).font(.body).frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline)
                    Text(value).font(.caption).foregroundColor(AppColors.Accent.disabled)
                }
                Spacer()
                Image(systemName: AppIcons.Misc.chevronRight).font(.caption).foregroundColor(AppColors.Accent.disabled)
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
    }
}
