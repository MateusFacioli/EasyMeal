//
//  PhoneVerificationView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 16/02/26.
//

import SwiftUI

struct PhoneVerificationView: View {
    @StateObject private var viewModel = PhoneVerificationViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Verificação de Telefone")
                .font(.title2)
                .fontWeight(.bold)

            PhoneVerificationFieldsView(viewModel: viewModel)

            PhoneVerificationFeedbackView(
                errorMessage: viewModel.errorMessage,
                successMessage: viewModel.successMessage
            )

            if viewModel.isLoading {
                ProgressView("Carregando...")
            }

            actionButton

            Spacer()
        }
        .padding()
        .onChange(of: viewModel.verifiedUser) { _, user in
            guard let user else { return }

            authViewModel.currentUser = user
            authViewModel.isAuthenticated = true
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if viewModel.isCodeSent {
            Button("Verificar Código", action: viewModel.verifyCode)
                .disabled(!viewModel.canVerifyCode)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    viewModel.canVerifyCode
                        ? AppColors.Accent.secondary
                        : AppColors.Accent.disabled
                )
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
        } else {
            Button("Enviar Código SMS", action: viewModel.sendSMSCode)
                .disabled(!viewModel.canSendCode)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    viewModel.canSendCode
                        ? AppColors.Accent.primary
                        : AppColors.Accent.disabled
                )
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
        }
    }
}

#Preview {
    PhoneVerificationView()
        .environmentObject(AuthViewModel())
}
