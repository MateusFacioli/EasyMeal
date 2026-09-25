//
//  ForgotPasswordView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var viewModel = ForgotPasswordViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: AppIcons.Navigation.close)
                            .font(.title2)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                    Spacer()
                }
                .padding()
                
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
                
                // Campo Email
                VStack(alignment: .leading, spacing: 5) {
                    Text("Email")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    TextField("seu@email. com", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(AppColors.Background.gradientGray)
                        .cornerRadius(10)
                        .onChange(of: viewModel.email) { _ in
                            viewModel.validateEmail()
                        }
                    
                    if let error = viewModel.emailError {
                        Text(error)
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.danger)
                    }
                }
                .padding(.horizontal)
                
                // Botão Enviar
                Button(action: {
                    viewModel.validateEmail()
                    
                    guard viewModel.isEmailValid else {
                        return
                    }
                    
                    viewModel.sendResetLink()
                }) {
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
                .background(viewModel.isEmailValid ? AppColors.Accent.primary : AppColors.Accent.disabled)
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
                .padding(.horizontal)
                .disabled(!viewModel.isEmailValid || viewModel.isLoading)
                
                // Mensagens
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.danger)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
                if let success = viewModel.successMessage {
                    Text(success)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.secondary)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    ForgotPasswordView()
}
