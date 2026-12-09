//
//  OrdersList.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//
import SwiftUI

struct OrdersList: View {
    let orders: [OrderModel]
    let onSelect: (OrderModel) -> Void
    let onUpdateStatus: (OrderModel, OrderStatus) -> Void

    var body: some View {
        List {
            ForEach(orders) { order in
                OrderCard(order: order)
                    .onTapGesture { onSelect(order) }
                    .swipeActions(edge: .trailing) {
                        if order.status == .pending {
                            Button {
                                onUpdateStatus(order, .confirmed)
                            } label: {
                                Label("Confirmar", systemImage: AppIcons.Navigation.checkmarkCircle)
                            }
                            .tint(AppColors.Accent.secondary)

                            Button("Cancelar") {
                                onUpdateStatus(order, .cancelled)
                            }
                            .tint(AppColors.Accent.danger)
                        }

                        if order.status == .confirmed {
                            Button {
                                onUpdateStatus(order, .preparing)
                            } label: {
                                Label("Preparar", systemImage: AppIcons.Misc.timer)
                            }
                            .tint(AppColors.Accent.tertiary)
                        }

                        if order.status == .preparing {
                            Button {
                                onUpdateStatus(order, .ready)
                            } label: {
                                Label("Pronto", systemImage: AppIcons.Navigation.checkmarkIcon)
                            }
                            .tint(AppColors.Accent.primary)
                        }
                    }
            }
        }
        .listStyle(PlainListStyle())
    }
}
