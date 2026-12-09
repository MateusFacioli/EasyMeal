//
//  OrdersEmptyState.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct OrdersEmptyState: View {
    let canShowAll: Bool
    let onShowAll: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: AppIcons.Business.cartPlus.description)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Accent.disabled)

            Text("Nenhum pedido encontrado")
                .font(.headline)
                .foregroundColor(AppColors.Accent.disabled)

            if canShowAll {
                Button("Mostrar Todos", action: onShowAll)
                    .foregroundColor(AppColors.Accent.primary)
            }
        }
        .frame(maxHeight: .infinity)
    }
}
