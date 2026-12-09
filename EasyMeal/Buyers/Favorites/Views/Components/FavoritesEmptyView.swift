//
//  FavoritesEmptyView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct FavoritesEmptyView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: AppIcons.Food.heartSlashFill)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Background.gradientGray)

            Text("Nenhum favorito ainda")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(AppColors.Accent.disabled)

            Text("Explore vendedores e adicione aos favoritos\npara encontrá-los facilmente depois")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            NavigationLink(destination: BuyerHomeView()) {
                Text("Explorar Vendedores")
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
            .padding(.top, 10)

            Spacer()
        }
    }
}
