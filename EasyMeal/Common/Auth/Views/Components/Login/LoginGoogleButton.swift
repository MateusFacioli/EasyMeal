//
//  LoginGoogleButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct LoginGoogleButton: View {
    let action: () -> Void
    let isLoading: Bool

    var body: some View {
        Button(action: action) {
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
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppColors.Background.gradientGray, lineWidth: 1)
            }
        }
        .padding(.horizontal)
        .disabled(isLoading)
    }
}
