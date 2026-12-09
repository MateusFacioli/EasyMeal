//
//  ForgotPasswordView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var viewModel = ForgotPasswordViewModel()
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                ForgotPasswordHeaderView(onClose: { dismiss() })
                Spacer()
                
                // Ícone
                Image(systemName: AppIcons.Misc.lock)
                    .font(.system(size: 60))
                    .foregroundColor(AppColors.Accent.tertiary)
                    .padding(.bottom, 10)
                
                Text("Esqueceu sua senha?")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Digite seu email e enviaremos um link para redefinir sua senha.")
                    .font(.subheadline)
                    .foregroundColor(AppColors.Accent.disabled)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                ForgotPasswordEmailField(
                    email: $viewModel.email,
                    errorMessage: viewModel.emailError,
                    onChange: viewModel.validateEmail
                )

                resetButton

                ForgotPasswordFeedbackView(
                    errorMessage: viewModel.errorMessage,
                    successMessage: viewModel.successMessage
                )

                Spacer()
            }
            .navigationBarHidden(true)
        }
    }

    private var resetButton: some View {
        Button(action: sendResetLink) {
            if viewModel.isLoading {
                ProgressView()
                    .tint(AppColors.Accent.white)
            } else {
                Text("Enviar Link de Recuperação")
                    .fontWeight(.semibold)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            viewModel.isEmailValid
                ? AppColors.Accent.primary
                : AppColors.Accent.disabled
        )
        .foregroundColor(AppColors.Accent.white)
        .cornerRadius(10)
        .padding(.horizontal)
        .disabled(!viewModel.isEmailValid || viewModel.isLoading)
    }

    private func sendResetLink() {
        viewModel.validateEmail()

        guard viewModel.isEmailValid else {
            return
        }

        viewModel.sendResetLink()
    }
}

#Preview {
    ForgotPasswordView()
}
