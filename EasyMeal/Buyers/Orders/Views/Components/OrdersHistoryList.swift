//
//  OrdersHistoryList.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct OrdersHistoryList: View {
    let orders: [OrderModel]
    let onSelect: (OrderModel) -> Void
    let onReorder: (OrderModel) -> Void

    var body: some View {
        List {
            ForEach(orders) { order in
                OrderHistoryCard(order: order)
                    .onTapGesture { onSelect(order) }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if order.status == .delivered {
                            Button {
                                onReorder(order)
                            } label: {
                                Label("Refazer", systemImage: AppIcons.Navigation.refresh)
                            }
                            .tint(AppColors.Accent.primary)
                        }
                    }
            }
        }
        .listStyle(PlainListStyle())
    }
}
