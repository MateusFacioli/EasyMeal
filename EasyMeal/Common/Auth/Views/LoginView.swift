//
//  LoginView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import Combine

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                LoginHeaderView(onBack: { dismiss() })
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .shadow(color: AppColors.Accent.primary, radius: 10, y: 3)

                LoginCredentialsView(
                    onForgotPassword: {
                        viewModel.showForgotPassword.toggle()
                    }
                )
                .environmentObject(viewModel)

                loginButton

                loginDivider

                LoginGoogleButton(
                    action: signInWithGoogle,
                    isLoading: viewModel.isLoading
                )

                AuthErrorMessageView(message: authViewModel.errorMessage)
                AuthErrorMessageView(message: viewModel.errorMessage)

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.showForgotPassword) {
            ForgotPasswordView()
        }
    }

    private var loginButton: some View {
        Button(action: signIn) {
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
        .background(AppColors.Accent.primary)
        .foregroundColor(AppColors.Accent.white)
        .cornerRadius(10)
        .padding(.horizontal)
        .disabled(!viewModel.isFormValid || authViewModel.isLoading)
    }

    private var loginDivider: some View {
        HStack {
            Divider()

            Text("ou")
                .foregroundColor(AppColors.Accent.black)
                .padding(.horizontal, 10)

            Divider()
        }
        .padding(.horizontal)
    }

    private func signIn() {
        viewModel.validateForm()

        guard viewModel.isFormValid else {
            return
        }

        authViewModel.signIn(
            email: viewModel.email,
            password: viewModel.password
        )
    }

    private func signInWithGoogle() {
        viewModel.errorMessage = nil

        guard let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            viewModel.errorMessage = "Não foi possível abrir o login do Google"
            return
        }

        viewModel.isLoading = true

        GoogleSignInService()
            .signInWithGoogle(presenting: rootViewController)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                viewModel.isLoading = false

                if case .failure(let error) = completion {
                    viewModel.errorMessage = FirebaseErrorHandler.handle(
                        error,
                        context: "GoogleSignIn"
                    )
                }
            } receiveValue: { user in
                viewModel.isLoading = false
                authViewModel.currentUser = user
                authViewModel.isAuthenticated = true
            }
            .store(in: &cancellables)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
