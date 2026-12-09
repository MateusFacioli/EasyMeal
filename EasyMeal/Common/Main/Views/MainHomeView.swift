//
//  MainHomeView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct MainHomeView: View {
    @StateObject private var sellerAuthVM = SellerAuthViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var navigateToSignup = false
    @State private var navigateToLogin = false

    var body: some View {
        Group {
            if authViewModel.isAuthenticated, authViewModel.currentUser != nil {
                MainTabView()
                    .environmentObject(authViewModel)
            } else {
                landingView
            }
        }
    }

    private var landingView: some View {
        NavigationView {
            VStack(spacing: 30) {
                MainHomeBrandHeader()

                Spacer()

                MainHomeUserTypeSelection(
                    onSellerSelected: selectSellerSignup,
                    onBuyerSelected: selectBuyerSignup
                )

                Spacer()

                MainHomeLoginPrompt {
                    navigateToLogin = true
                }
            }
            .navigationBarHidden(true)
            .background(navigationLinks)
        }
        .onAppear {
            refreshAuthenticatedUserIfNeeded()
        }
    }

    private var navigationLinks: some View {
        Group {
            NavigationLink(
                destination: SignupView()
                    .environmentObject(sellerAuthVM)
                    .environmentObject(authViewModel),
                isActive: $navigateToSignup
            ) {
                EmptyView()
            }

            NavigationLink(
                destination: LoginView()
                    .environmentObject(authViewModel),
                isActive: $navigateToLogin
            ) {
                EmptyView()
            }
        }
    }

    private func selectSellerSignup() {
        sellerAuthVM.userType = .seller
        navigateToSignup = true
    }

    private func selectBuyerSignup() {
        sellerAuthVM.userType = .buyer
        navigateToSignup = true
    }

    private func refreshAuthenticatedUserIfNeeded() {
        guard authViewModel.isAuthenticated,
              authViewModel.currentUser == nil else {
            return
        }

        authViewModel.refreshCurrentUser()
    }
}

#Preview {
    MainHomeView()
}
