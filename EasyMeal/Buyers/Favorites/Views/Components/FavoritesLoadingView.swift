//
//  FavoritesLoadingView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct FavoritesLoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            ProgressView("Carregando favoritos...")
                .scaleEffect(1.2)

            Text("Buscando seus vendedores favoritos")
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)

            Spacer()
        }
    }
}
