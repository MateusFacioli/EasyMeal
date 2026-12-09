//
//  OrdersView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct OrdersView: View {
    @StateObject private var viewModel = OrdersViewModel()
    @State private var selectedFilter: OrderFilter = .all
    @State private var showOrderDetail = false
    @State private var selectedOrder: OrderModel?

    private var filteredOrders: [OrderModel] {
        switch selectedFilter {
        case .all: viewModel.orders
        case .pending: viewModel.orders.filter { $0.status == .pending }
        case .confirmed: viewModel.orders.filter { $0.status == .confirmed }
        case .preparing: viewModel.orders.filter { $0.status == .preparing }
        case .ready: viewModel.orders.filter { $0.status == .ready }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            OrdersFilterBar(
                selectedFilter: selectedFilter,
                orders: viewModel.orders,
                onSelect: { selectedFilter = $0 }
            )

            if filteredOrders.isEmpty {
                OrdersEmptyState(
                    canShowAll: selectedFilter != .all,
                    onShowAll: { selectedFilter = .all }
                )
            } else {
                OrdersList(
                    orders: filteredOrders,
                    onSelect: presentOrderDetail,
                    onUpdateStatus: updateOrderStatus
                )
            }
        }
        .navigationTitle("Pedidos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { viewModel.loadOrders(refresh: true) }) {
                        Label("Atualizar", systemImage: AppIcons.Navigation.refresh)
                    }

                    Button(action: {}) {
                        Label("Relatório", systemImage: AppIcons.Business.chart)
                    }

                    Button(action: {}) {
                        Label("Filtrar por Data", systemImage: AppIcons.Business.calendar)
                    }
                } label: {
                    Image(systemName: AppIcons.Navigation.menuIcon)
                }
            }
        }
        .sheet(isPresented: $showOrderDetail) {
            if let order = selectedOrder {
                OrderDetailView(order: order)
            }
        }
        .onAppear {
            viewModel.loadOrders()
        }
    }

    private func presentOrderDetail(_ order: OrderModel) {
        selectedOrder = order
        showOrderDetail = true
    }

    private func updateOrderStatus(_ order: OrderModel, to status: OrderStatus) {
        viewModel.updateOrderStatus(order.id, to: status)
    }
}
