//
//  EditBuyerProfileView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct EditBuyerProfileView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = EditBuyerProfileViewModel()
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                // MARK: - Seção Informações Pessoais
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Nome Completo")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                        
                        TextField("Seu nome completo", text: $viewModel.fullName)
                            .textContentType(.name)
                            .onChange(of: viewModel.fullName) { _ in
                                viewModel.validateName()
                            }
                        
                        if let error = viewModel.nameError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.danger)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Telefone")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                        
                        TextField("(11) 99999-9999", text: $viewModel.phone)
                            .keyboardType(.phonePad)
                            .onChange(of: viewModel.phone) { _ in
                                viewModel.formatPhone()
                                viewModel.validatePhone()
                            }
                        
                        if let error = viewModel.phoneError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(AppColors.Accent.danger)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Endereço")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                        
                        TextField("Rua, número, bairro, cidade", text: $viewModel.address)
                            .textContentType(.fullStreetAddress)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                        
                        Text(viewModel.email)
                            .foregroundColor(AppColors.Text.secondary)
                            .font(.subheadline)
                    }
                    
                } header: {
                    Text("Informações Pessoais")
                } footer: {
                    Text("O email não pode ser alterado")
                }
                
                // MARK: - Seção Preferências
                Section {
                    HStack {
                        Image(systemName: AppIcons.Location.currentLocation)
                            .foregroundColor(AppColors.Accent.primary)
                        Picker("Raio de Busca", selection: $viewModel.searchRadius) {
                            Text("100 metros").tag(100.0)
                            Text("300 metros").tag(300.0)
                            Text("500 metros").tag(500.0)
                            Text("1 km").tag(1000.0)
                            Text("1.5 km").tag(1500.0)
                        }
                    }
                    
                    HStack {
                        Image(systemName: AppIcons.Payment.creditCard)
                            .foregroundColor(AppColors.Accent.secondary)
                        Picker("Pagamento Preferido", selection: $viewModel.preferredPayment) {
                            Text("PIX").tag("PIX")
                            Text("Cartão de Crédito").tag("Cartão")
                            Text("Cartão de Débito").tag("Débito")
                            Text("Dinheiro").tag("Dinheiro")
                        }
                    }
                } header: {
                    Text("Preferências de Busca")
                }
                
                // MARK: - Seção Notificações
                Section {
                    Toggle(isOn: $viewModel.newSellersNotification) {
                        HStack {
                            Image(systemName: AppIcons.Business.store)
                                .foregroundColor(AppColors.Accent.tertiary)
                            Text("Novos Comerciantes")
                        }
                    }
                    
                    Toggle(isOn: $viewModel.offersNotification) {
                        HStack {
                            Image(systemName: AppIcons.Misc.tag)
                                .foregroundColor(AppColors.Accent.prepared)
                            Text("Ofertas Especiais")
                        }
                    }
                    
                    Toggle(isOn: $viewModel.orderUpdatesNotification) {
                        HStack {
                            Image(systemName: AppIcons.TabBar.clock)
                                .foregroundColor(AppColors.Accent.primary)
                            Text("Atualizações de Pedidos")
                        }
                    }
                } header: {
                    Text("Notificações")
                } footer: {
                    Text("Você receberá notificações push sobre estas atividades")
                }
                
                // MARK: - Mensagens de erro/sucesso
                if let error = viewModel.errorMessage {
                    Section {
                        HStack {
                            Image(systemName: AppIcons.Status.warning)
                                .foregroundColor(AppColors.Accent.danger)
                            Text(error)
                                .foregroundColor(AppColors.Accent.danger)
                                .font(.caption)
                        }
                    }
                }
                
                if viewModel.isLoading {
                    Section {
                        HStack {
                            Spacer()
                            ProgressView("Carregando perfil...")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        if viewModel.hasChanges {
                            // Poderia mostrar alerta de confirmação
                        }
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.saveChanges {
                            dismiss()
                        }
                    }) {
                        if viewModel.isSaving {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Text("Salvar")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(!viewModel.hasChanges || !viewModel.isFormValid || viewModel.isSaving)
                }
            }
            .onAppear {
                viewModel.loadProfile()
            }
            .alert("Sucesso", isPresented: $showSuccessAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text(viewModel.successMessage ?? "Perfil atualizado com sucesso!")
            }
        }
    }
}

#Preview {
    EditBuyerProfileView()
}
