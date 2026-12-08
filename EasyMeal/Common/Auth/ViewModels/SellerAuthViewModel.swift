//
//  SellerAuthViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import Combine
import Foundation
import UIKit

class SellerAuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var userType: UserType = .buyer
    @Published var documentNumber = ""
    @Published var email = ""
    @Published var name = ""
    @Published var businessName = ""
    @Published var phoneNumber = ""
    @Published var address = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var shouldNavigateToProfile = false

    // Erros específicos
    @Published var documentError: String?
    @Published var emailError: String?
    @Published var nameError: String?
    @Published var businessNameError: String?
    @Published var phoneError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?

    private let authService: AuthServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var documentPlaceholder: String {
        return userType == .seller ? "00.000.000/0000-00" : "000.000.000-00"
    }

    var isDocumentValid: Bool {
        return Validators.isValidDocument(documentNumber.onlyNumbers())
    }

    var isEmailValid: Bool {
        return Validators.isValidEmail(email)
    }

    var isNameValid: Bool {
        return name.count >= 3
    }

    var isBusinessNameValid: Bool {
        return userType == .buyer || businessName.count >= 3
    }

    var isPhoneValid: Bool {
        return Validators.isValidPhone(phoneNumber)
    }

    var isPasswordValid: Bool {
        return password.count >= Constants.Validation.minPasswordLength
    }

    var passwordsMatch: Bool {
        return password == confirmPassword && !confirmPassword.isEmpty
    }

    var isFormValid: Bool {
        let baseValid = isDocumentValid && isEmailValid && isNameValid && isPhoneValid && isPasswordValid && passwordsMatch

        if userType == .seller {
            return baseValid && isBusinessNameValid
        }

        return baseValid
    }

    // MARK: - Init
    init(authService: AuthServiceProtocol = AuthService()) {
        self.authService = authService
    }

    // MARK: - Validation Methods
    func validateDocument() {
        if documentNumber.isEmpty {
            documentError = nil
        } else if !isDocumentValid {
            documentError = userType == .seller ? "CNPJ inválido" : "CPF inválido"
        } else {
            documentError = nil
        }
    }

    func validateEmail() {
        if email.isEmpty {
            emailError = nil
        } else if !isEmailValid {
            emailError = "Email inválido"
        } else {
            emailError = nil
        }
    }

    func validateName() {
        if name.isEmpty {
            nameError = nil
        } else if !isNameValid {
            nameError = "Mínimo 3 caracteres"
        } else {
            nameError = nil
        }
    }

    func validateBusinessName() {
        if userType == .seller {
            if businessName.isEmpty {
                businessNameError = nil
            } else if !isBusinessNameValid {
                businessNameError = "Mínimo 3 caracteres"
            } else {
                businessNameError = nil
            }
        }
    }

    func validatePhone() {
        if phoneNumber.isEmpty {
            phoneError = nil
            return
        }

        let validation = Validators.validatePhone(phoneNumber)

        if !validation.isValid {
            phoneError = validation.error
        } else {
            phoneError = nil
        }
    }

    func formatPhoneNumber() {
        phoneNumber = Validators.formatPhone(phoneNumber)
    }

    func validatePassword() {
        if password.isEmpty {
            passwordError = nil
        } else if !isPasswordValid {
            passwordError = "Mínimo \(Constants.Validation.minPasswordLength) caracteres"
        } else {
            passwordError = nil
        }
    }

    func validateConfirmPassword() {
        if confirmPassword.isEmpty {
            confirmPasswordError = nil
        } else if !passwordsMatch {
            confirmPasswordError = "Senhas não conferem"
        } else {
            confirmPasswordError = nil
        }
    }

    func validateAll() {
        validateDocument()
        validateEmail()
        validateName()
        validateBusinessName()
        validatePhone()
        validatePassword()
        validateConfirmPassword()

        if !isFormValid {
            if !isDocumentValid {
                errorMessage = userType == .seller ? "CNPJ inválido" : "CPF inválido"
            } else if !isEmailValid {
                errorMessage = "Email inválido"
            } else if !isNameValid {
                errorMessage = "Nome muito curto"
            } else if userType == .seller && !isBusinessNameValid {
                errorMessage = "Nome fantasia muito curto"
            } else if !isPhoneValid {
                errorMessage = phoneError ?? "Telefone inválido"
            } else if !isPasswordValid {
                errorMessage = "Senha muito curta (mínimo \(Constants.Validation.minPasswordLength) caracteres)"
            } else if !passwordsMatch {
                errorMessage = "Senhas não conferem"
            }
        } else {
            errorMessage = nil
        }
    }

    // MARK: - Formatting
    func formatDocumentNumber() {
        let numbers = documentNumber.onlyNumbers()

        if userType == .seller {
            documentNumber = Validators.formatCNPJ(numbers)
        } else {
            documentNumber = Validators.formatCPF(numbers)
        }
    }

    // MARK: - Sign Up
    func signUp() {
        validateAll()

        guard isFormValid else {
            return
        }

        isLoading = true
        errorMessage = nil
        successMessage = nil

        let user = UserModel(
            email: email,
            name: name,
            cpf_cnpj: documentNumber.onlyNumbers(),
            phone: phoneNumber.onlyNumbers(),
            address: address.isEmpty ? nil : address,
            userType: userType,
            isPhoneVerified: false,
            profileImageURL: nil,
            createdAt: Date(),
            fcmToken: nil
        )

        print("📝 Enviando cadastro: \(user.email) como \(user.userType.rawValue)")

        authService.signUp(
            user: user,
            password: password,
            businessName: businessName.isEmpty ? nil : businessName
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            self?.isLoading = false
            if case .failure(let error) = completion {
                self?.errorMessage = FirebaseErrorHandler.handle(error, context: "signUp")
                print("❌ Erro no cadastro: \(error.localizedDescription)")
            }
        } receiveValue: { [weak self] user in
            print("✅ Cadastro bem sucedido: \(user.email)")
            self?.successMessage = "Conta criada com sucesso!"
            self?.shouldNavigateToProfile = true

            // Feedback háptico
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        .store(in: &cancellables)
    }
    
    func resetForm() {
        documentNumber = ""
        email = ""
        name = ""
        businessName = ""
        phoneNumber = ""
        address = ""
        password = ""
        confirmPassword = ""

        documentError = nil
        emailError = nil
        nameError = nil
        businessNameError = nil
        phoneError = nil
        passwordError = nil
        confirmPasswordError = nil

        errorMessage = nil
        successMessage = nil
        isLoading = false
    }
}

// MARK: - String Extension
extension String {
    func onlyNumbers() -> String {
        return self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }
}
