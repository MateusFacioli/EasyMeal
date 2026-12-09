//
//  SellerDashboardQuickActions.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerDashboardQuickActions: View {
    let onMenu: () -> Void
    let onSchedule: () -> Void
    let onLocation: () -> Void
    let onOrders: () -> Void
    let onFinancial: () -> Void
    let onReceivePayment: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ações Rápidas")
                .font(.headline)

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 12
            ) {
                QuickActionButton(
                    title: "Cardápio",
                    icon: AppIcons.Business.menu,
                    color: AppColors.Accent.primary,
                    action: onMenu
                )
                QuickActionButton(
                    title: "Agenda",
                    icon: AppIcons.Business.schedule,
                    color: AppColors.Accent.tertiary,
                    action: onSchedule
                )
                QuickActionButton(
                    title: "Localização",
                    icon: AppIcons.Location.currentLocation,
                    color: AppColors.Accent.secondary,
                    action: onLocation
                )
                QuickActionButton(
                    title: "Pedidos",
                    icon: AppIcons.TabBar.orders,
                    color: AppColors.Accent.prepared,
                    action: onOrders
                )
                QuickActionButton(
                    title: "Finanças",
                    icon: AppIcons.Payment.dollar,
                    color: AppColors.Accent.warning,
                    action: onFinancial
                )
                QuickActionButton(
                    title: "Clientes",
                    icon: AppIcons.Business.clients,
                    color: AppColors.Accent.disabled,
                    action: {}
                )
                QuickActionButton(
                    title: "Estoque",
                    icon: AppIcons.Business.inventory,
                    color: AppColors.Accent.danger,
                    action: {}
                )
                QuickActionButton(
                    title: "Receber",
                    icon: AppIcons.Business.qrCode,
                    color: AppColors.Accent.info,
                    action: onReceivePayment
                )
            }
        }
        .padding(.horizontal)
    }
}
