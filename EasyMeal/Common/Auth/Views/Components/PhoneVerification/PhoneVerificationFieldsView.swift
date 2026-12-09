//
//  PhoneVerificationFieldsView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//
import SwiftUI

struct PhoneVerificationFieldsView: View {
    @ObservedObject var viewModel: PhoneVerificationViewModel

    var body: some View {
        VStack(spacing: 16) {
            TextField("Digite seu telefone (+55...)", text: $viewModel.phoneNumber)
                .keyboardType(.phonePad)
                .padding()
                .background(AppColors.Background.gradientGray)
                .cornerRadius(10)
                .disabled(viewModel.isCodeSent)
                .opacity(viewModel.isCodeSent ? 0.5 : 1.0)

            if viewModel.isCodeSent {
                TextField("Código SMS", text: $viewModel.verificationCode)
                    .keyboardType(.numberPad)
                    .padding()
                    .background(AppColors.Background.gradientGray)
                    .cornerRadius(10)
            }
        }
    }
}
