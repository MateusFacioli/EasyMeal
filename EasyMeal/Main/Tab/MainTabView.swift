//
//  MainTabView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var hasAttemptedLoad = false

    var body: some View {
        Group {
            if !authViewModel.isAuthenticated {
                MainHomeView()
                    .environmentObject(authViewModel)
            } else if let user = authViewModel.currentUser {
                if user.isSeller {
                    SellerTabView()
                } else {
                    BuyerTabView()
                }
            } else {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Carregando seu perfil...")
                        .font(.headline)
                        .foregroundColor(AppColors.Accent.disabled)
                    Text("Isso pode levar alguns segundos")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                .onAppear {
                    if !hasAttemptedLoad {
                        hasAttemptedLoad = true
                        authViewModel.refreshCurrentUser()
                    }
                }
            }
        }
        .onAppear {
            if authViewModel.currentUser == nil && authViewModel.isAuthenticated {
                authViewModel.refreshCurrentUser()
            }
        }
    }
}
