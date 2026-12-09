//
//  SellerDashboardView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
struct SellerDashboardView: View {
    @StateObject private var viewModel = SellerDashboardViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showWeeklySchedule = false
    @State private var showLocation = false
    @State private var showMenu = false
    @State private var showOrders = false
    @State private var showFinancial = false
    @State private var showReceivePayment = false
    @State private var showOnlineAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SellerDashboardStatusCard(
                    isOnline: viewModel.isOnline,
                    onTap: handleOnlineStatusTap
                )

                if !viewModel.recentOrders.isEmpty {
                    SellerDashboardOrdersSection(
                        orders: Array(viewModel.recentOrders.prefix(3)),
                        onShowAll: { showOrders = true }
                    )
                }

                if !viewModel.todaySchedules.isEmpty {
                    SellerDashboardSchedulesSection(
                        schedules: viewModel.todaySchedules,
                        onShowAll: { showWeeklySchedule = true }
                    )
                }

                SellerDashboardQuickActions(
                    onMenu: { showMenu = true },
                    onSchedule: { showWeeklySchedule = true },
                    onLocation: { showLocation = true },
                    onOrders: { showOrders = true },
                    onFinancial: { showFinancial = true },
                    onReceivePayment: { showReceivePayment = true }
                )
            }
            .padding(.vertical)
        }
        .background(AppColors.Background.primary)
        .sheet(isPresented: $showWeeklySchedule) {
            WeeklyScheduleView()
        }
        .sheet(isPresented: $showLocation) {
            LocationSetupView()
        }
        .sheet(isPresented: $showMenu) {
            MenuSetupView()
        }
        .sheet(isPresented: $showOrders) {
            OrdersView()
        }
        .sheet(isPresented: $showFinancial) {
            FinancialView()
        }
        .sheet(isPresented: $showReceivePayment) {
            GenerateQrCodeView(
                orderId: "ORD-\\(UUID().uuidString.prefix(8))",
                customerEmail: authViewModel.currentUser?.email ?? "cliente@email.com",
                customerId: authViewModel.currentUser?.id ?? "",
                amount: 35.90,
                date: Date()
            )
        }
        .alert("Deseja Ficar Disponível?", isPresented: $showOnlineAlert) {
            Button("Sim, ficar online") {
                updateOnlineStatus(true)
            }

            Button("Permanecer offline", role: .cancel) {
                updateOnlineStatus(false)
            }
        } message: {
            Text("Garanta que esteja com seus produtos organizados, na localização e horário corretos.")
        }
        .onAppear {
            viewModel.loadDashboardData()
        }
    }

    private func handleOnlineStatusTap() {
        if viewModel.isOnline {
            updateOnlineStatus(false)
        } else {
            showOnlineAlert = true
        }
    }

    private func updateOnlineStatus(_ isOnline: Bool) {
        viewModel.isOnline = isOnline
        viewModel.updateOnlineStatus(isOnline)
    }
}

#Preview {
    NavigationView {
        SellerDashboardView()
    }
}
