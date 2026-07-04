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
    @State private var showOnlineAlert = false
    @State private var pendingOnlineValue = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header com status
                headerView

                // Card de Status
                statusCardsView

                // Card de Resumo
                summaryCardView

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
        .navigationBarHidden(true)
        .sheet(isPresented: $showWeeklySchedule) {
            WeeklyScheduleView()
        }
        .alert("Ficar Online?", isPresented: $showOnlineAlert) {
            Button("Sim, ficar online") {
                viewModel.isOnline = true
                viewModel.updateOnlineStatus(true)
            }
            Button("Permanecer offline", role: .cancel) {
                viewModel.isOnline = false
                viewModel.updateOnlineStatus(false)
            }
        } message: {
            Text(
                "Garanta que esteja com seus produtos organizados, na localização e horário corretos. Poderá alterar esses parâmetros antes de prosseguir e ficar disponível a todos os clientes."
            )
        }
        .onAppear {
            viewModel.loadDashboardData()
        }
    }

    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Gerencie seu negócio")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }
            }
            Spacer()
            Text("Ficar Online ?")
                .font(.subheadline).foregroundColor(.gray)
            Toggle("", isOn: $viewModel.isOnline)
                .toggleStyle(SwitchToggleStyle(tint: .green))
                .labelsHidden()
                .scaleEffect(0.8)
                .onChange(of: viewModel.isOnline) { newValue in
                    if newValue {
                        showOnlineAlert = true
                    } else {
                        viewModel.updateOnlineStatus(false)
                    }
                }
        }
        .padding(.horizontal)
    }

    // MARK: - Status Cards
    private var statusCardsView: some View {
        HStack(spacing: 15) {
            StatusCard(
                title: "Online",
                value: viewModel.isOnline ? "Sim" : "Não",
                icon: viewModel.isOnline
                    ? "checkmark.circle.fill" : "xmark.circle.fill",
                color: viewModel.isOnline ? .green : .red
            )
            StatusCard(
                title: "Pedidos Hoje",
                value: "\(viewModel.todayOrders)",
                icon: "cart.fill",
                color: .blue
            )
            StatusCard(
                title: "Avaliação",
                value: viewModel.formattedRating,
                icon: "star.fill",
                color: .orange
            )
        }
        .padding(.horizontal)
    }

    // MARK: - Summary
    private var summaryCardView: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Resumo do Dia").font(.headline)
            HStack {
                SummaryItem(
                    title: "Faturamento",
                    value: viewModel.todayRevenue,
                    change: viewModel.revenueChange
                )
                Divider().frame(height: 40)
                SummaryItem(
                    title: "Novos Clientes",
                    value: "\(viewModel.newCustomers)",
                    change: viewModel.customersChange
                )
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.1), radius: 5)
        }
        .padding(.horizontal)
    }

    // MARK: - Recent Orders
    private var recentOrdersView: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Pedidos Recentes").font(.headline)
                Spacer()
                NavigationLink(destination: OrdersView()) {
                    Text("Ver Todos").font(.caption).foregroundColor(.blue)
                }
            }
            ForEach(viewModel.recentOrders.prefix(3)) { order in
                OrderRow(order: order)
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Quick Actions
    private var quickActionsView: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Ações Rápidas").font(.headline)
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 15
            ) {
                QuickActionButton(
                    title: "Cardápio",
                    icon: "menucard.fill",
                    color: .blue
                ) {}
                QuickActionButton(
                    title: "Agenda Semanal",
                    icon: "calendar.badge.clock",
                    color: .orange
                ) {
                    showWeeklySchedule = true
                }

                QuickActionButton(
                    title: "Localização",
                    icon: "location.fill",
                    color: .green
                ) {}
                QuickActionButton(
                    title: "Estoque",
                    icon: "cube.box.fill",
                    color: .purple
                ) {}
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Today Schedules
    private var todaySchedulesView: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Horários de Hoje").font(.headline)
                Spacer()
                Button(action: { showWeeklySchedule = true }) {
                    Text("Ver Todos").font(.caption).foregroundColor(.blue)
                }
            }
            ForEach(viewModel.todaySchedules) { schedule in
                ScheduleRow(schedule: schedule)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    NavigationView {
        SellerDashboardView()
    }
}
