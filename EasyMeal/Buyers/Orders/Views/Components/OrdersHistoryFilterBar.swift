//
//  OrdersHistoryFilterBar.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct OrdersHistoryFilterBar: View {
    let selectedFilter: OrderHistoryFilter
    let orders: [OrderModel]
    let onSelect: (OrderHistoryFilter) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(OrderHistoryFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.title,
                        count: count(for: filter),
                        isSelected: selectedFilter == filter,
                        action: { onSelect(filter) }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .background(AppColors.Background.secondary)
    }

    private func count(for filter: OrderHistoryFilter) -> Int {
        switch filter {
        case .all: orders.count
        case .pending: orders.filter { $0.status == .pending || $0.status == .confirmed || $0.status == .preparing }.count
        case .completed: orders.filter { $0.status == .delivered }.count
        case .cancelled: orders.filter { $0.status == .cancelled }.count
        }
    }
}
