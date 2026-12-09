//
//  SignupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI

struct SignupView: View {
    @EnvironmentObject var sellerAuthVM: SellerAuthViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var navigateToMain = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SignupHeaderView(
                    title: sellerAuthVM.userType == .seller
                        ? "Cadastro Comerciante"
                        : "Cadastro Cliente",
                    onBack: { dismiss() }
                )

                SignupFormFieldsView()
                    .environmentObject(sellerAuthVM)

                signupButton

                SignupFeedbackView(
                    errorMessage: sellerAuthVM.errorMessage,
                    successMessage: sellerAuthVM.successMessage
                )

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onChange(of: authViewModel.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated && authViewModel.currentUser != nil {
                navigateToMain = true
            }
        }
        .fullScreenCover(isPresented: $navigateToMain) {
            MainTabView()
                .environmentObject(authViewModel)
        }
        .onAppear {
            sellerAuthVM.resetForm()
        }
        .onChange(of: sellerAuthVM.userType) { _, _ in
            sellerAuthVM.resetForm()
        }
    }

    private var signupButton: some View {
        Button(action: signUp) {
            if sellerAuthVM.isLoading {
                ProgressView()
                    .tint(AppColors.Accent.white)
            } else {
                Text("Cadastrar")
                    .fontWeight(.semibold)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            sellerAuthVM.isFormValid
                ? AppColors.Accent.primary
                : AppColors.Accent.disabled
        )
        .foregroundColor(AppColors.Accent.white)
        .cornerRadius(10)
        .padding(.horizontal)
        .disabled(!sellerAuthVM.isFormValid || sellerAuthVM.isLoading)
    }

    private func signUp() {
        sellerAuthVM.validateAll()

        guard sellerAuthVM.isFormValid else {
            return
        }

        let user = UserModel(
            id: UUID().uuidString,
            email: sellerAuthVM.email,
            name: sellerAuthVM.name,
            cpf_cnpj: sellerAuthVM.documentNumber,
            phone: sellerAuthVM.phoneNumber,
            address: sellerAuthVM.address.isEmpty ? nil : sellerAuthVM.address,
            userType: sellerAuthVM.userType,
            isPhoneVerified: false,
            profileImageURL: nil,
            createdAt: Date(),
            fcmToken: nil
        )

        let businessName = sellerAuthVM.userType == .seller
            ? (sellerAuthVM.businessName.isEmpty
                ? sellerAuthVM.name
                : sellerAuthVM.businessName)
            : nil

        authViewModel.signUp(
            user: user,
            password: sellerAuthVM.password,
            businessName: businessName
        )
    }
}

#Preview {
    SignupView()
        .environmentObject(SellerAuthViewModel())
        .environmentObject(AuthViewModel())
}
