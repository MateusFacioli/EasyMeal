//
//  FavoritesErrorView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct FavoritesErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: AppIcons.Status.warning)
                .font(.system(size: 50))
                .foregroundColor(AppColors.Accent.tertiary)

            Text(message)
                .font(.headline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Tentar novamente", action: onRetry)
                .buttonStyle(.bordered)

            Spacer()
        }
    }
}
