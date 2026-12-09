//
//  ForgotPasswordFeedbackView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct ForgotPasswordFeedbackView: View {
    let errorMessage: String?
    let successMessage: String?

    var body: some View {
        VStack(spacing: 8) {
            if let errorMessage {
                messageText(errorMessage, color: AppColors.Accent.danger)
            }

            if let successMessage {
                messageText(successMessage, color: AppColors.Accent.secondary)
            }
        }
        .padding(.horizontal)
        .multilineTextAlignment(.center)
    }

    private func messageText(_ message: String, color: Color) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(color)
    }
}
