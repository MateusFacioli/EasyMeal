//
//  OrderDetailView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine

struct OrderDetailView: View {
    let order: OrderModel
    @Environment(\.presentationMode) var presentationMode
    @State private var showConfirmAlert = false
    @State private var showCancelAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Text("Pedido #\(order.id.prefix(8))")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(order.createdAt, style: .date)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                    .padding(.top)
                    
                    // Status
                    HStack {
                        Text(order.status.rawValue)
                            .font(.headline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(statusColor(for: order.status))
                            .foregroundColor(AppColors.Accent.white)
                            .cornerRadius(20)
                        
                        Spacer()
                        
                        Text(order.formattedTotal)
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal)
                    
                    // Informações do Cliente
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Informações do Cliente")
                            .font(.headline)
                        
                        InfoRow(icon: AppIcons.TabBar.profile, title: "Estabelecimento",  value: order.customerName, color: AppColors.Accent.primary)
                        InfoRow(icon: AppIcons.Communication.phone, title: "Contato", value: order.customerPhone, color: AppColors.Accent.warning)
                        
                        if let notes = order.notes {
                            InfoRow(icon: AppIcons.Communication.note, title: "Notas", value: notes, color: AppColors.Accent.secondary)
                        }
                    }
                    .padding()
                    .background(AppColors.SystemGray.gray6)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Itens do Pedido
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Itens do Pedido")
                            .font(.headline)
                        
                        ForEach(order.items) { item in
                            OrderItemRow(item: item)
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("Total")
                                .font(.headline)
                            Spacer()
                            Text(order.formattedTotal)
                                .font(.headline)
                        }
                    }
                    .padding()
                    .background(AppColors.SystemGray.gray6)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Ações
                    if order.status == .pending {
                        VStack(spacing: 10) {
                            Button(action: { showConfirmAlert = true }) {
                                Text("Confirmar Pedido")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColors.Accent.secondary)
                                    .foregroundColor(AppColors.Accent.white)
                                    .cornerRadius(10)
                            }
                            
                            Button(action: { showCancelAlert = true }) {
                                Text("Cancelar Pedido")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColors.Accent.danger)
                                    .foregroundColor(AppColors.Accent.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 30)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Fechar") {
                presentationMode.wrappedValue.dismiss()
            })
            .alert("Confirmar Pedido", isPresented: $showConfirmAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Confirmar", role: .destructive) {
                    // Call confirm order logic here
                    // e.g., viewModel.confirmOrder(order)
                    presentationMode.wrappedValue.dismiss()
                }
            } message: {
                Text("Tem certeza que deseja confirmar este pedido?")
            }
            .alert("Cancelar Pedido", isPresented: $showCancelAlert) {
                Button("Voltar", role: .cancel) { }
                Button("Cancelar Pedido", role: .destructive) {
                    // Call cancel order logic here
                    // e.g., viewModel.cancelOrder(order)
                    presentationMode.wrappedValue.dismiss()
                }
            } message: {
                Text("Tem certeza que deseja cancelar este pedido?")
            }
        }
    }
}
