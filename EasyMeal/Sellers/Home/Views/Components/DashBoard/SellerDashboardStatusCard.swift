//
//  SellerDashboardStatusCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerDashboardStatusCard: View {
    let isOnline: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                        .frame(width: 56, height: 56)

                    Image(systemName: isOnline ? AppIcons.Status.online : AppIcons.Status.offline)
                        .font(.title2)
                        .foregroundColor(
                            isOnline
                                ? AppColors.Accent.white
                                : AppColors.Accent.disabled
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(isOnline ? "Você está Online" : "Você está Offline")
                        .font(.headline)
                        .foregroundColor(AppColors.Text.primary)

                    Text(
                        isOnline
                            ? "Seu negócio está visível para clientes próximos"
                            : "Toque para ficar disponível para clientes"
                    )
                    .font(.caption)
                    .foregroundColor(
                        isOnline
                            ? AppColors.Accent.secondary
                            : AppColors.Accent.disabled
                    )
                    .lineLimit(2)
                }

                Spacer()

                Circle()
                    .fill(isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    .frame(width: 12, height: 12)
                    .overlay {
                        Circle()
                            .stroke(AppColors.Accent.white, lineWidth: 2)
                    }
            }
            .padding()
            .background(AppColors.Background.secondary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
    }
}
