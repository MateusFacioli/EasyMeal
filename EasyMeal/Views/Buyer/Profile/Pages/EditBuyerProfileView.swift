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
                            .foregroundColor(.gray)
                        
                        TextField("Seu nome completo", text: $viewModel.fullName)
                            .textContentType(.name)
                            .onChange(of: viewModel.fullName) { _ in
                                viewModel.validateName()
                            }
                        
                        if let error = viewModel.nameError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Telefone")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("(11) 99999-9999", text: $viewModel.phone)
                            .keyboardType(.phonePad)
                            .onChange(of: viewModel.phone) { _ in
                                viewModel.formatPhone()
                                viewModel.validatePhone()
                            }
                        
                        if let error = viewModel.phoneError {
                            Text(error)
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Endereço")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        TextField("Rua, número, bairro, cidade", text: $viewModel.address)
                            .textContentType(.fullStreetAddress)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text(viewModel.email)
                            .foregroundColor(.secondary)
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
                        Image(systemName: "location.fill")
                            .foregroundColor(.blue)
                        Picker("Raio de Busca", selection: $viewModel.searchRadius) {
                            Text("500 metros").tag(500.0)
                            Text("1 km").tag(1000.0)
                            Text("2 km").tag(2000.0)
                            Text("5 km").tag(5000.0)
                            Text("10 km").tag(10000.0)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "creditcard.fill")
                            .foregroundColor(.green)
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
                            Image(systemName: "storefront.fill")
                                .foregroundColor(.orange)
                            Text("Novos Comerciantes")
                        }
                    }
                    
                    Toggle(isOn: $viewModel.offersNotification) {
                        HStack {
                            Image(systemName: "tag.fill")
                                .foregroundColor(.purple)
                            Text("Ofertas Especiais")
                        }
                    }
                    
                    Toggle(isOn: $viewModel.orderUpdatesNotification) {
                        HStack {
                            Image(systemName: "clock.fill")
                                .foregroundColor(.blue)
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
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(error)
                                .foregroundColor(.red)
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
