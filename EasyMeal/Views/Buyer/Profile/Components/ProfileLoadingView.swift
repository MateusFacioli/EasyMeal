//
//  ProfileLoadingView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//


import SwiftUI

struct ProfileLoadingView: View {
    let errorMessage: String?
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .padding(.bottom, 10)
            
            Text("Carregando seu perfil...")
                .font(.headline)
                .foregroundColor(.appTextSecondary)
            
            Text("Buscando suas informações")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.appDanger)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.top, 8)
            }
            
            Button(action: onRetry) {
                Text("Tentar novamente")
                    .font(.subheadline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.appAccent)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}
