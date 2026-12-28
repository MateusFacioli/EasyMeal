//
//  OrderConfirmationSheet.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 28/12/26.
//

import SwiftUI

struct OrderConfirmationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: MenuTabViewModel
    let seller: Seller

    @State private var selectedPaymentMethod = "PIX"
    @State private var orderNotes = ""

    private let paymentOptions: [(title: String, icon: String)] = [
        ("PIX", AppIcons.Business.qrCode),
        ("Cartão", AppIcons.Payment.creditCardIcon),
        ("Dinheiro", AppIcons.Payment.moneyIcon)
    ]

    var body: some View {
        NavigationStack {
            List {
                if !seller.isOnline {
                    Section {
                        HStack(spacing: 10) {
                            Image(systemName: AppIcons.Status.warning)
                                .foregroundColor(AppColors.Accent.warning)
                            Text("Este comerciante está offline no momento. Seu pedido ficará registrado como pendente.")
                                .font(.caption)
                                .foregroundColor(AppColors.Text.secondary)
                        }
                    }
                }

                // Resumo dos itens selecionados
                Section("Itens do Pedido (\(viewModel.totalItemsCount))") {
                    if viewModel.selectedMenuItemsWithQuantity.isEmpty {
                        Text("Nenhum item selecionado.")
                            .foregroundColor(AppColors.Text.secondary)
                    } else {
                        ForEach(viewModel.selectedMenuItemsWithQuantity, id: \.item.id) { entry in
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(entry.item.name)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text("\(entry.quantity)x \(entry.item.formattedPrice)")
                                        .font(.caption)
                                        .foregroundColor(AppColors.Text.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text((entry.item.price * Double(entry.quantity)).formattedAsCurrency)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundColor(AppColors.Accent.secondary)

                                    QuantityStepperView(
                                        quantity: entry.quantity,
                                        isEnabled: true,
                                        isCompact: true,
                                        onDecrement: {
                                            viewModel.decrementQuantity(for: entry.item)
                                            if viewModel.totalItemsCount == 0 {
                                                dismiss()
                                            }
                                        },
                                        onIncrement: {
                                            viewModel.incrementQuantity(for: entry.item)
                                        }
                                    )
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Seus dados
                Section("Seus Dados") {
                    TextField("Seu nome", text: $viewModel.customerName)
                        .textContentType(.name)
                    TextField("Telefone (opcional)", text: $viewModel.customerPhone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                }

                // Forma de pagamento
                Section("Forma de Pagamento") {
                    ForEach(paymentOptions, id: \.title) { option in
                        Button {
                            selectedPaymentMethod = option.title
                        } label: {
                            HStack {
                                Image(systemName: option.icon)
                                    .foregroundColor(AppColors.Brand.primaryOrange)
                                    .frame(width: 24)
                                Text(option.title)
                                    .foregroundColor(AppColors.Text.primary)
                                Spacer()
                                if selectedPaymentMethod == option.title {
                                    Image(systemName: AppIcons.Navigation.checkmark)
                                        .foregroundColor(AppColors.Accent.secondary)
                                }
                            }
                        }
                    }
                }

                // Observações
                Section("Observações") {
                    TextField("Ex: Sem cebola, ponto da carne, troco para R$ 50...", text: $orderNotes, axis: .vertical)
                        .lineLimit(2...4)
                }

                // Total
                Section {
                    HStack {
                        Text("Estabelecimento")
                            .foregroundColor(AppColors.Text.secondary)
                        Spacer()
                        Text(seller.businessName)
                            .fontWeight(.medium)
                    }

                    if let prepTime = viewModel.estimatedPreparationTime {
                        HStack {
                            Text("Preparo estimado")
                                .foregroundColor(AppColors.Text.secondary)
                            Spacer()
                            Text("\(prepTime) min")
                                .fontWeight(.medium)
                        }
                    }

                    HStack {
                        Text("Total do Pedido")
                            .font(.headline)
                        Spacer()
                        Text(viewModel.formattedOrderTotal)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.Accent.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Confirmar Pedido")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Voltar") {
                        dismiss()
                    }
                    .disabled(viewModel.isSubmittingOrder)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    viewModel.placeOrder(
                        seller: seller,
                        paymentMethod: selectedPaymentMethod,
                        notes: orderNotes
                    )
                } label: {
                    HStack {
                        if viewModel.isSubmittingOrder {
                            ProgressView()
                                .tint(.white)
                            Text("Enviando pedido...")
                                .fontWeight(.semibold)
                        } else {
                            Image(systemName: AppIcons.Navigation.checkmark)
                            Text("Confirmar Pedido • \(viewModel.formattedOrderTotal)")
                                .fontWeight(.bold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        viewModel.totalItemsCount > 0 && !viewModel.isSubmittingOrder
                            ? AppColors.Brand.primaryOrange
                            : AppColors.Accent.disabled
                    )
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
                .disabled(viewModel.totalItemsCount == 0 || viewModel.isSubmittingOrder)
                .padding()
                .background(AppColors.Background.secondary)
                .shadow(color: AppColors.Shadow.soft, radius: 6, y: -2)
            }
        }
    }
}
