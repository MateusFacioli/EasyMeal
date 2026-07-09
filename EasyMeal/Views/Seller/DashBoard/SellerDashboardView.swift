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
                // Header
                headerView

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
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .sheet(isPresented: $showWeeklySchedule) {
            WeeklyScheduleView()
        }
        .sheet(isPresented: $showLocation) {
            LocationSetupView()
        }.sheet(isPresented: $showMenu) {
            MenuSetupView()
        }.sheet(isPresented: $showOrders) {
            OrdersView()
        }.sheet(isPresented: $showFinancial) {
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

    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Gerencie seu negócio")
                .font(.largeTitle)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 8)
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
                        .fill(viewModel.isOnline ? Color.green : Color.red)
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: viewModel.isOnline ? "antenna.radiowaves.left.and.right" : "antenna.radiowaves.left.and.right.slash")
                        .font(.title2)
                        .foregroundColor(viewModel.isOnline ? .white : .gray)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.isOnline ? "Você está Online" : "Você está Offline")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(viewModel.isOnline
                         ? "Seu negócio está visível para clientes próximos"
                         : "Toque para ficar disponível para clientes")
                        .font(.caption)
                        .foregroundColor(viewModel.isOnline ? .green : .gray)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Indicador de status
                Circle()
                    .fill(viewModel.isOnline ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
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
                        .foregroundColor(.blue)
                }
            }
            
            VStack(spacing: 8) {
                ForEach(viewModel.recentOrders.prefix(3)) { order in
                    OrderRow(order: order)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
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
                QuickActionButton(title: "Cardápio", icon: "menucard.fill", color: .blue) {
                    showMenu = true
                }
                QuickActionButton(title: "Agenda", icon: "calendar.badge.clock", color: .orange) {
                    showWeeklySchedule = true
                }
                QuickActionButton(title: "Localização", icon: "location.fill", color: .green) {
                    showLocation = true
                }
                QuickActionButton(title: "Pedidos", icon: "cart.fill", color: .purple) {
                    showOrders = true
                }
                QuickActionButton(title: "Finanças", icon: "dollarsign.circle.fill", color: .teal) {
                    showFinancial = true
                }
                QuickActionButton(title: "Clientes", icon: "person.2.fill", color: .pink) {}
                QuickActionButton(title: "Estoque", icon: "cube.box.fill", color: .red) {}
                QuickActionButton(title: "Receber", icon: "qrcode", color: .cyan) {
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
                        .foregroundColor(.blue)
                }
            }
            
            VStack(spacing: 8) {
                ForEach(viewModel.todaySchedules) { schedule in
                    ScheduleRow(schedule: schedule)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
        }
        .padding(.horizontal)
    }
}

#Preview {
    NavigationView {
        SellerDashboardView()
    }
}
