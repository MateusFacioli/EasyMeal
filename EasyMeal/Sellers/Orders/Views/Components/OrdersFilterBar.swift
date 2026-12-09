//
//  OrdersFilterBar.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct OrdersFilterBar: View {
    let selectedFilter: OrderFilter
    let orders: [OrderModel]
    let onSelect: (OrderFilter) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(OrderFilter.allCases, id: \.self) { filter in
                    FilterButton(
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
        .background(AppColors.Background.primary)
    }

    private func count(for filter: OrderFilter) -> Int {
        switch filter {
        case .all: orders.count
        case .pending: orders.filter { $0.status == .pending }.count
        case .confirmed: orders.filter { $0.status == .confirmed }.count
        case .preparing: orders.filter { $0.status == .preparing }.count
        case .ready: orders.filter { $0.status == .ready }.count
        }
    }
}
