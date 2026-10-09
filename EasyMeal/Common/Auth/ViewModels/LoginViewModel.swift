//
//  LoginViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine

class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var showForgotPassword = false
    @Published var didLoginAsSeller = false
    
    private let authService: AuthServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    var isFormValid: Bool {
        return Validators.isValidEmail(email) && !password.isEmpty && password.count >= 6
    }
    
    init(authService: AuthServiceProtocol = AuthService()) {
        self.authService = authService
    }
    
    func validateEmail() {
        if email.isEmpty {
            emailError = nil
        } else if !Validators.isValidEmail(email) {
            emailError = "Email inválido"
        } else {
            emailError = nil
        }
    }
    
    func validatePassword() {
        if password.isEmpty {
            passwordError = nil
        } else if password.count < 6 {
            passwordError = "Mínimo 6 caracteres"
        } else {
            passwordError = nil
        }
    }
    
    func validateForm() {
        validateEmail()
        validatePassword()
        
        if email.isEmpty {
            errorMessage = "Digite seu email"
        } else if password.isEmpty {
            errorMessage = "Digite sua senha"
        } else {
            errorMessage = nil
        }
    }
    
    func login() {
        validateForm()
        
        guard isFormValid else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        authService.signIn(email: email, password: password)
            .receive(on: RunLoop.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = FirebaseErrorHandler.handle(error, context: "login")
                }
            } receiveValue: { [weak self] user in
                if user.userType == .seller {
                    self?.didLoginAsSeller = true
                }
            }
            .store(in: &cancellables)
    }
}
