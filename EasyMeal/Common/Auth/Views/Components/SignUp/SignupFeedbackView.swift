//
//  SignupFeedbackView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SignupFeedbackView: View {
    let errorMessage: String?
    let successMessage: String?

    var body: some View {
        VStack(spacing: 8) {
            if let errorMessage {
                feedbackText(errorMessage, color: AppColors.Accent.danger)
            }

            if let successMessage {
                feedbackText(successMessage, color: AppColors.Accent.secondary)
            }
        }
        .padding(.horizontal)
        .multilineTextAlignment(.center)
    }

    private func feedbackText(_ message: String, color: Color) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(color)
    }
}
