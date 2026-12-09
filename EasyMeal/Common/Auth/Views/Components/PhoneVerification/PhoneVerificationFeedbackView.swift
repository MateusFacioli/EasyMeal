//
//  PhoneVerificationFeedbackView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct PhoneVerificationFeedbackView: View {
    let errorMessage: String?
    let successMessage: String?

    var body: some View {
        VStack(spacing: 8) {
            if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(AppColors.Accent.danger)
                    .font(.caption)
            }

            if let successMessage {
                Text(successMessage)
                    .foregroundColor(AppColors.Accent.secondary)
                    .font(.caption)
            }
        }
    }
}
