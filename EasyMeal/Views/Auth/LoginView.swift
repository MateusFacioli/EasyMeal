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
    @State private var showSellerHome = false
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }
                Spacer()
                Text("Login")
                    .font(.headline)
                Spacer()
            }
            .padding()
            
            Spacer()
            
            // Formulário
            VStack(spacing: 20) {
                TextField("Email", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                
                SecureField("Senha", text: $viewModel.password)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                
                Button("Esqueci minha senha") {
                    viewModel.showForgotPassword.toggle()
                }
                .font(.caption)
                .foregroundColor(.blue)
                .sheet(isPresented: $viewModel.showForgotPassword) {
                    ForgotPasswordView()
                }
            }
            .padding(.horizontal)
            
            // Botão Login
            Button(action: {
                authViewModel.signIn(email: viewModel.email, password: viewModel.password)
            }) {
                if authViewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Logar")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(!viewModel.email.isEmpty && !viewModel.password.isEmpty ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(10)
            .padding(.horizontal)
            .disabled(viewModel.email.isEmpty || viewModel.password.isEmpty || authViewModel.isLoading)
            
            // Botão para login via Google
            Button(action: {
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let rootViewController = windowScene.windows.first?.rootViewController else {
                    viewModel.errorMessage = "Não foi possível abrir o login do Google"
                    return
                }
                
                viewModel.isLoading = true
                viewModel.errorMessage = nil
                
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
                    Image(systemName: "g.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                    Text("Entrar com Google")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .foregroundColor(.primary)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            .disabled(viewModel.isLoading)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            // Link para Cadastro
            NavigationLink(destination: MainHomeView()) {
                Text("Não tem uma conta? Cadastre-se")
                    .foregroundColor(.blue)
            }
            .padding(.bottom, 30)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.showForgotPassword) {
            ForgotPasswordView()
        }
    }
}
