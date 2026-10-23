//
//  SellerDashboardView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
//MARK: FIX MATT REMOVER MOCK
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
                // Status
                onlineStatusAction

                // Pedidos Recentes
                if !viewModel.recentOrders.isEmpty {
                    recentOrdersView
                }

                // Próximos Horários
                if !viewModel.todaySchedules.isEmpty {
                    todaySchedulesView
                }

                // Ações Rápidas
                quickActionsView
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
                orderId: "ORD-\(UUID().uuidString.prefix(8))",
                customerEmail: authViewModel.currentUser?.email ?? "cliente@email.com",
                customerId: authViewModel.currentUser?.id ?? "",
                amount: 35.90,
                date: Date()
            )
        }
        .alert("Deseja Ficar Disponível?", isPresented: $showOnlineAlert) {
            Button("Sim, ficar online") {
                viewModel.isOnline = true
                viewModel.updateOnlineStatus(true)
            }
            Button("Permanecer offline", role: .cancel) {
                viewModel.isOnline = false
                viewModel.updateOnlineStatus(false)
            }
        } message: {
            Text("Garanta que esteja com seus produtos organizados, na localização e horário corretos.")
        }
        .onAppear {
            viewModel.loadDashboardData()
        }
    }

        //MARK: Status
    private var onlineStatusAction: some View {
        Button(action: {
            if viewModel.isOnline {
                viewModel.isOnline = false
                viewModel.updateOnlineStatus(false)
            } else {
                showOnlineAlert = true
            }
        }) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(viewModel.isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: viewModel.isOnline ? AppIcons.Status.online : AppIcons.Status.offline)
                        .font(.title2)
                        .foregroundColor(viewModel.isOnline ? AppColors.Accent.white : AppColors.Accent.disabled)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.isOnline ? "Você está Online" : "Você está Offline")
                        .font(.headline)
                        .foregroundColor(AppColors.Text.primary)
                    
                    Text(viewModel.isOnline
                         ? "Seu negócio está visível para clientes próximos"
                         : "Toque para ficar disponível para clientes")
                        .font(.caption)
                        .foregroundColor(viewModel.isOnline ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Indicador de status
                Circle()
                    .fill(viewModel.isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(AppColors.Accent.white, lineWidth: 2)
                    )
            }
            .padding()
            .background(AppColors.Background.secondary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
    }

    // MARK: - Recent Orders
    private var recentOrdersView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Pedidos Recentes")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: OrdersView()) {
                    Text("Ver Todos")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.primary)
                }
            }
            
            VStack(spacing: 8) {
                ForEach(viewModel.recentOrders.prefix(3)) { order in
                    OrderRow(order: order)
                }
            }
            .padding()
            .background(AppColors.Background.secondary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
    }

    // MARK: - Quick Actions
    private var quickActionsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ações Rápidas")
                .font(.headline)
            
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 12
            ) {
                QuickActionButton(title: "Cardápio", icon: AppIcons.Business.menu, color: AppColors.Accent.primary) {
                    showMenu = true
                }
                QuickActionButton(title: "Agenda", icon: AppIcons.Business.schedule, color: AppColors.Accent.tertiary) {
                    showWeeklySchedule = true
                }
                QuickActionButton(title: "Localização", icon: AppIcons.Location.currentLocation, color: AppColors.Accent.secondary) {
                    showLocation = true
                }
                QuickActionButton(title: "Pedidos", icon: AppIcons.TabBar.orders, color: AppColors.Accent.prepared) {
                    showOrders = true
                }
                QuickActionButton(title: "Finanças", icon: AppIcons.Payment.dollar, color: AppColors.Accent.warning) {
                    showFinancial = true
                }
                QuickActionButton(title: "Clientes", icon: AppIcons.Business.clients, color: AppColors.Accent.disabled) {}
                QuickActionButton(title: "Estoque", icon: AppIcons.Business.inventory, color: AppColors.Accent.danger) {}
                QuickActionButton(title: "Receber", icon: AppIcons.Business.qrCode, color: AppColors.Accent.info) {
                    showReceivePayment = true
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Today Schedules
    private var todaySchedulesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Horários de Hoje")
                    .font(.headline)
                Spacer()
                Button(action: { showWeeklySchedule = true }) {
                    Text("Ver Todos")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.primary)
                }
            }
            
            VStack(spacing: 8) {
                ForEach(viewModel.todaySchedules) { schedule in
                    ScheduleRow(schedule: schedule)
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

#Preview {
    NavigationView {
        SellerDashboardView()
    }
}
