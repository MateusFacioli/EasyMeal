//
//  AuthErrorMessageView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct AuthErrorMessageView: View {
    let message: String?

    var body: some View {
        if let message, !message.isEmpty {
            HStack(spacing: 8) {
                Image(systemName: AppIcons.Status.warning)
                    .foregroundColor(AppColors.Accent.danger)

                Text(message)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.danger)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColors.Accent.danger.opacity(0.1))
            .cornerRadius(10)
            .padding(.horizontal)
        }
    }
}
