//
//  PhoneVerificationViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import Combine
import Foundation

final class PhoneVerificationViewModel: ObservableObject {
    @Published var phoneNumber = ""
    @Published var verificationCode = ""
    @Published private(set) var isCodeSent = false
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published private(set) var verifiedUser: UserModel?

    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol = AuthService()) {
        self.authService = authService
    }

    var canSendCode: Bool {
        !phoneNumber.trimmingCharacters(in: .whitespaces).isEmpty && !isLoading
    }

    var canVerifyCode: Bool {
        verificationCode.trimmingCharacters(in: .whitespaces).count == 6 && !isLoading
    }

    func sendSMSCode() {
        errorMessage = nil
        successMessage = nil
        isLoading = true

        authService.startPhoneVerification(phoneNumber: phoneNumber) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }

                self.isLoading = false

                switch result {
                case .success:
                    self.isCodeSent = true
                    self.successMessage = "Código enviado! Verifique seu SMS."
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func verifyCode() {
        errorMessage = nil
        successMessage = nil
        isLoading = true

        authService.verifyPhoneCode(
            code: verificationCode,
            phoneNumber: phoneNumber
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }

                self.isLoading = false

                switch result {
                case .success(let user):
                    self.verifiedUser = user
                    self.successMessage = "Telefone verificado com sucesso!"
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
