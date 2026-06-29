//
//  SignupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine

struct SignupView: View {
    @EnvironmentObject var sellerAuthVM: SellerAuthViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var navigateToMain = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text(sellerAuthVM.userType == .seller ? "Cadastro Comerciante" : "Cadastro Cliente")
                        .font(.headline)
                    Spacer()
                }
                .padding()
                
                // Formulário
                VStack(spacing: 15) {
                    // Documento
                    VStack(alignment: .leading, spacing: 5) {
                        Text(sellerAuthVM.userType == .seller ? "CNPJ" : "CPF")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField(sellerAuthVM.documentPlaceholder, text: $sellerAuthVM.documentNumber)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.documentNumber) { _ in
                                sellerAuthVM.formatDocumentNumber()
                                sellerAuthVM.validateDocument()
                            }
                        
                        if let error = sellerAuthVM.documentError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Email
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("seu@email.com", text: $sellerAuthVM.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.email) { _ in
                                sellerAuthVM.validateEmail()
                            }
                        
                        if let error = sellerAuthVM.emailError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Nome/Razão Social
                    VStack(alignment: .leading, spacing: 5) {
                        Text(sellerAuthVM.userType == .seller ? "Razão Social" : "Nome Completo")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField(sellerAuthVM.userType == .seller ? "Nome da Empresa" : "Seu nome completo", text: $sellerAuthVM.name)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.name) { _ in
                                sellerAuthVM.validateName()
                            }
                        
                        if let error = sellerAuthVM.nameError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Nome Fantasia (apenas seller)
                    if sellerAuthVM.userType == .seller {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Nome Fantasia")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("Ex: Lanches do Zé", text: $sellerAuthVM.businessName)
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                                .onChange(of: sellerAuthVM.businessName) { _ in
                                    sellerAuthVM.validateBusinessName()
                                }
                            
                            if let error = sellerAuthVM.businessNameError {
                                Text(error)
                                    .font(.caption2)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    // Telefone
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Telefone")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("(11) 99999-9999", text: $sellerAuthVM.phoneNumber)
                            .keyboardType(.phonePad)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.phoneNumber) { _ in
                                sellerAuthVM.formatPhoneNumber()
                                sellerAuthVM.validatePhone()
                            }
                        
                        if let error = sellerAuthVM.phoneError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Endereço
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Endereço (opcional)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("Rua, número, bairro", text: $sellerAuthVM.address)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    // Senha
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Senha")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        SecureField("Mínimo 6 caracteres", text: $sellerAuthVM.password)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.password) { _ in
                                sellerAuthVM.validatePassword()
                            }
                        
                        if let error = sellerAuthVM.passwordError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Confirmar Senha
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Confirmar Senha")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        SecureField("Digite a senha novamente", text: $sellerAuthVM.confirmPassword)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .onChange(of: sellerAuthVM.confirmPassword) { _ in
                                sellerAuthVM.validateConfirmPassword()
                            }
                        
                        if let error = sellerAuthVM.confirmPasswordError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Botão Cadastrar
                Button(action: {
                    sellerAuthVM.validateAll()
                    
                    guard sellerAuthVM.isFormValid else {
                        return
                    }
                    
                    sellerAuthVM.signUp()
                }) {
                    if sellerAuthVM.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Cadastrar")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(sellerAuthVM.isFormValid ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.horizontal)
                .disabled(!sellerAuthVM.isFormValid || sellerAuthVM.isLoading)
                
                // Mensagens
                if let error = sellerAuthVM.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
                if let success = sellerAuthVM.successMessage {
                    Text(success)
                        .font(.caption)
                        .foregroundColor(.green)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onChange(of: authViewModel.isAuthenticated) { isAuthenticated in
            if isAuthenticated && authViewModel.currentUser != nil {
                navigateToMain = true
            }
        }
        .fullScreenCover(isPresented: $navigateToMain) {
            MainTabView()
                .environmentObject(authViewModel)
        }
    }
}

#Preview {
    SignupView()
        .environmentObject(SellerAuthViewModel())
        .environmentObject(AuthViewModel())
}
