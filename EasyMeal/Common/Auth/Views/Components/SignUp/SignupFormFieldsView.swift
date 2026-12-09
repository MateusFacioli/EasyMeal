//
//  SignupFormFieldsView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SignupFormFieldsView: View {
    @EnvironmentObject private var viewModel: SellerAuthViewModel

    var body: some View {
        VStack(spacing: 15) {
            SignupTextField(
                title: viewModel.userType == .seller ? "CNPJ" : "CPF",
                placeholder: viewModel.documentPlaceholder,
                text: $viewModel.documentNumber,
                keyboardType: .numberPad,
                errorMessage: viewModel.documentError
            ) {
                viewModel.formatDocumentNumber()
                viewModel.validateDocument()
            }

            SignupTextField(
                title: "Email",
                placeholder: "seu@email.com",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                autocapitalization: .never,
                errorMessage: viewModel.emailError,
                onChange: viewModel.validateEmail
            )

            SignupTextField(
                title: viewModel.userType == .seller ? "Razão Social" : "Nome Completo",
                placeholder: viewModel.userType == .seller
                    ? "Nome da Empresa"
                    : "Seu nome completo",
                text: $viewModel.name,
                errorMessage: viewModel.nameError,
                onChange: viewModel.validateName
            )

            if viewModel.userType == .seller {
                SignupTextField(
                    title: "Nome Fantasia",
                    placeholder: "Ex: Lanches do Zé",
                    text: $viewModel.businessName,
                    errorMessage: viewModel.businessNameError,
                    onChange: viewModel.validateBusinessName
                )
            }

            SignupTextField(
                title: "Telefone",
                placeholder: "(11) 99999-9999",
                text: $viewModel.phoneNumber,
                keyboardType: .phonePad,
                errorMessage: viewModel.phoneError
            ) {
                viewModel.formatPhoneNumber()
                viewModel.validatePhone()
            }

            SignupTextField(
                title: "Endereço (opcional)",
                placeholder: "Rua, número, bairro",
                text: $viewModel.address
            )

            SignupTextField(
                title: "Senha",
                placeholder: "Mínimo 6 caracteres",
                text: $viewModel.password,
                isSecure: true,
                errorMessage: viewModel.passwordError,
                onChange: viewModel.validatePassword
            )

            SignupTextField(
                title: "Confirmar Senha",
                placeholder: "Digite a senha novamente",
                text: $viewModel.confirmPassword,
                isSecure: true,
                errorMessage: viewModel.confirmPasswordError,
                onChange: viewModel.validateConfirmPassword
            )
        }
        .padding(.horizontal)
    }
}

private struct SignupTextField: View {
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
