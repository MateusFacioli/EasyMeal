//
//  LoginCredentialsView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct LoginCredentialsView: View {
    @EnvironmentObject private var viewModel: LoginViewModel
    let onForgotPassword: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            LoginField(
                title: "Email",
                placeholder: "seu@email.com",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                autocapitalization: .never,
                errorMessage: viewModel.emailError,
                onChange: viewModel.validateEmail
            )

            LoginField(
                title: "Senha",
                placeholder: "Digite sua senha",
                text: $viewModel.password,
                isSecure: true,
                errorMessage: viewModel.passwordError,
                onChange: viewModel.validatePassword
            )

            Button("Esqueci minha senha", action: onForgotPassword)
                .font(.caption)
                .foregroundColor(AppColors.Accent.primary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal)
    }
}

private struct LoginField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isSecure = false
    var errorMessage: String?
    var onChange: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.Accent.black)

            field
                .keyboardType(keyboardType)
                .textInputAutocapitalization(autocapitalization)
                .padding()
                .background(AppColors.Background.gradientGray)
                .cornerRadius(10)
                .onChange(of: text) { _, _ in
                    onChange()
                }

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.danger)
            }
        }
    }

    @ViewBuilder
    private var field: some View {
        if isSecure {
            SecureField(placeholder, text: $text)
        } else {
            TextField(placeholder, text: $text)
        }
    }
}
