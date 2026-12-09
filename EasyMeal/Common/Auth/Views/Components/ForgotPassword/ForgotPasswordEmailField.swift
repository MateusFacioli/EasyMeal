//
//  ForgotPasswordEmailField.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct ForgotPasswordEmailField: View {
    @Binding var email: String
    let errorMessage: String?
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Email")
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)

            TextField("seu@email.com", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .padding()
                .background(AppColors.Background.gradientGray)
                .cornerRadius(10)
                .onChange(of: email) { _, _ in
                    onChange()
                }

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.danger)
            }
        }
        .padding(.horizontal)
    }
}
