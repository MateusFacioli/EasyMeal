//
//  MainHomeUserTypeSelection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct MainHomeUserTypeSelection: View {
    let onSellerSelected: () -> Void
    let onBuyerSelected: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Como você quer usar o app?")
                .font(.headline)

            VStack(spacing: 15) {
                Button(action: onSellerSelected) {
                    UserTypeCard(
                        icon: AppIcons.Business.store,
                        title: "Sou Comerciante",
                        subtitle: "Vendo alimentos ou bebidas",
                        color: AppColors.Accent.primary
                    )
                }

                Button(action: onBuyerSelected) {
                    UserTypeCard(
                        icon: AppIcons.TabBar.profile,
                        title: "Sou Cliente",
                        subtitle: "Quero comprar alimentos",
                        color: AppColors.Accent.tertiary
                    )
                }
            }
        }
        .padding(.horizontal)
    }
}
