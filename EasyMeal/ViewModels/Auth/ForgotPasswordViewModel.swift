//
//  ForgotPasswordViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine

class ForgotPasswordViewModel: ObservableObject {
    @Published var email = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var emailError: String?
    
    private let authService: AuthServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    var isEmailValid: Bool {
        return Validators.isValidEmail(email)
    }
    
    init(authService: AuthServiceProtocol = AuthService()) {
        self.authService = authService
    }
    
    func validateEmail() {
        if email.isEmpty {
            emailError = "Digite seu email"
        } else if !isEmailValid {
            emailError = "Email inválido"
        } else {
            emailError = nil
        }
    }
    
    func sendResetLink() {
        validateEmail()
        
        guard isEmailValid else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        authService.resetPassword(email: email)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = FirebaseErrorHandler.handle(error, context: "resetPassword")
                }
            } receiveValue: { [weak self] _ in
                self?.successMessage = "Email enviado com sucesso! Verifique sua caixa de entrada e spam."
            }
            .store(in: &cancellables)
    }
}
