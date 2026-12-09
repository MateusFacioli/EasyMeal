//
//  OrdersHistoryView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct OrdersHistoryView: View {
    @StateObject private var viewModel = OrdersHistoryViewModel()
    @State private var selectedFilter: OrderHistoryFilter = .all
    @State private var selectedOrder: OrderModel?
    @State private var showOrderDetail = false
    @State private var showReorderConfirmation = false
    @State private var orderToReorder: OrderModel?

    private var filteredOrders: [OrderModel] {
        switch selectedFilter {
        case .all: viewModel.orders
        case .pending: viewModel.orders.filter { $0.status == .pending || $0.status == .confirmed || $0.status == .preparing }
        case .completed: viewModel.orders.filter { $0.status == .delivered }
        case .cancelled: viewModel.orders.filter { $0.status == .cancelled }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            OrdersHistoryFilterBar(
                selectedFilter: selectedFilter,
                orders: viewModel.orders,
                onSelect: { selectedFilter = $0 }
            )

            if viewModel.isLoading {
                ProgressView("Carregando pedidos...") 
                    .frame(maxHeight: .infinity)
            } else if filteredOrders.isEmpty {
                EmptyOrdersView(filter: selectedFilter)
            } else {
                OrdersHistoryList(
                    orders: filteredOrders,
                    onSelect: presentOrderDetail,
                    onReorder: requestReorder
                )
            }
        }
        .navigationTitle("Meus Pedidos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.loadOrders(refresh: true) }) {
                    Image(systemName: AppIcons.Navigation.refresh)
                }
            }
        }
        .sheet(isPresented: $showOrderDetail) {
            if let order = selectedOrder {
                OrderHistoryDetailView(order: order)
            }
        }
        .alert("Refazer Pedido", isPresented: $showReorderConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Confirmar") {
                if let order = orderToReorder {
                    viewModel.reorder(order: order)
                }
            }
        } message: {
            Text("Deseja refazer este pedido?")
        }
        .onAppear {
            viewModel.loadOrders()
        }
    }

    private func presentOrderDetail(_ order: OrderModel) {
        selectedOrder = order
        showOrderDetail = true
    }

    private func requestReorder(_ order: OrderModel) {
        orderToReorder = order
        showReorderConfirmation = true
    }
}
