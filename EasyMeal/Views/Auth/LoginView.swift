//
//  LoginView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine
import GoogleSignIn

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: AppIcons.Navigation.back)
                            .font(.title2)
                            .foregroundColor(AppColors.Text.primary)
                    }
                    Spacer()
                    Text("Login")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                }
                .padding()
                
                // Logo
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .shadow(color: AppColors.Accent.primary, radius: 10, y: 3)
                
                // Formulário
                VStack(spacing: 20) {
                    // Email
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.black)
                        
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
                    
                    // Senha
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Senha")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.black)
                        
                        SecureField("Digite sua senha", text: $viewModel.password)
                            .padding()
                            .background(AppColors.Background.gradientGray)
                            .cornerRadius(10)
                            .onChange(of: viewModel.password) { _ in
                                viewModel.validatePassword()
                            }
                        
                        if let error = viewModel.passwordError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.danger)
                        }
                    }
                    
                    // Esqueci minha senha
                    Button("Esqueci minha senha") {
                        viewModel.showForgotPassword.toggle()
                    }
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.primary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.horizontal)
                
                // Botão Login
                Button(action: {
                    viewModel.validateForm()
                    
                    guard viewModel.isFormValid else {
                        return
                    }
                    
                    authViewModel.signIn(email: viewModel.email, password: viewModel.password)
                }) {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(AppColors.Accent.white)
                    } else {
                        Text("Entrar")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isFormValid ? AppColors.Accent.primary : AppColors.Accent.primary)
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
                .padding(.horizontal)
                .disabled(!viewModel.isFormValid || authViewModel.isLoading)
                
                // Separador
                HStack {
                    VStack { Divider() }
                    Text("ou")
                        .foregroundColor(AppColors.Accent.black)
                        .padding(.horizontal, 10)
                    VStack { Divider() }
                }
                .padding(.horizontal)
                
                // Botão Google
                Button(action: {
                    viewModel.errorMessage = nil
                    
                    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                          let rootViewController = windowScene.windows.first?.rootViewController else {
                        viewModel.errorMessage = "Não foi possível abrir o login do Google"
                        return
                    }
                    
                    viewModel.isLoading = true
                    
                    let googleService = GoogleSignInService()
                    googleService.signInWithGoogle(presenting: rootViewController)
                        .receive(on: DispatchQueue.main)
                        .sink { completion in
                            viewModel.isLoading = false
                            if case .failure(let error) = completion {
                                viewModel.errorMessage = FirebaseErrorHandler.handle(error, context: "GoogleSignIn")
                                print("❌ Erro Google Sign-In: \(error.localizedDescription)")
                            }
                        } receiveValue: { user in
                            print("✅ Google Sign-In sucesso: \(user.email)")
                            viewModel.isLoading = false
                            authViewModel.currentUser = user
                            authViewModel.isAuthenticated = true
                        }
                        .store(in: &cancellables)
                }) {
                    HStack {
                        Image(systemName: AppIcons.Misc.google)
                            .foregroundColor(AppColors.Accent.danger)
                            .font(.title3)
                        Text("Entrar com Google")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.Accent.white)
                    .foregroundColor(AppColors.Text.primary)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(AppColors.Background.gradientGray, lineWidth: 1)
                    )
                }
                .padding(.horizontal)
                .disabled(viewModel.isLoading)
                
                // Alerta de erro
                if let error = authViewModel.errorMessage, !error.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: AppIcons.Status.warning)
                            .foregroundColor(AppColors.Accent.danger)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.danger)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.Accent.danger.opacity(0.1))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                
                if let error = viewModel.errorMessage, !error.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: AppIcons.Status.warning)
                            .foregroundColor(AppColors.Accent.danger)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.danger)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.Accent.danger.opacity(0.1))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.showForgotPassword) {
            ForgotPasswordView()
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
