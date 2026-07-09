//
//  GenerateQrCodeView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import SwiftUI

struct GenerateQrCodeView: View {
    @StateObject private var viewModel: GenerateQrCodeViewModel
    @Environment(\.dismiss) var dismiss

    init(
        orderId: String,
        customerEmail: String,
        customerId: String,
        amount: Double,
        date: Date
    ) {
        _viewModel = StateObject(
            wrappedValue: GenerateQrCodeViewModel(
                orderId: orderId,
                customerEmail: customerEmail,
                customerId: customerId,
                amount: amount,
                date: date
            )
        )
    }

    var body: some View {
        VStack(spacing: 24) {
            headerView

            ScrollView {
                VStack(spacing: 24) {
                    orderInfoSection
                    qrCodeSection
                    tokenSection
                    shareSection
                    Spacer(minLength: 30)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .onAppear { viewModel.generate() }
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("QR Code do Pedido")
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
        .padding(.top)
    }

    // MARK: - Order Info
    private var orderInfoSection: some View {
        VStack(spacing: 8) {
            InfoRowView(
                icon: "person.fill",
                title: "Cliente",
                value: viewModel.maskedEmail
            )
            InfoRowView(
                icon: "number",
                title: "Pedido",
                value: viewModel.shortOrderId
            )
            InfoRowView(
                icon: "dollarsign.circle.fill",
                title: "Valor",
                value: viewModel.formattedAmount
            )
            InfoRowView(
                icon: "calendar",
                title: "Data",
                value: viewModel.formattedDate
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    // MARK: - QR Code
    private var qrCodeSection: some View {
        VStack(spacing: 16) {
            Text("Apresente este QR Code ao cliente")
                .font(.subheadline).foregroundColor(.gray)

            if let image = viewModel.qrCodeImage {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                    )
            } else {
                ProgressView()
                    .frame(width: 250, height: 250)
            }

            Text(
                "O cliente deve escanear este QR Code\npara confirmar o pagamento"
            )
            .font(.caption)
            .foregroundColor(.gray)
            .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5)
        .padding(.horizontal)
    }

    // MARK: - Token
    private var tokenSection: some View {
        VStack(spacing: 12) {
            Text("Token de Verificação")
                .font(.headline)

            HStack(spacing: 12) {
                Text(viewModel.tokenCode)
                    .font(.title2)
                    .fontWeight(.bold)
                    .monospaced()
                    .foregroundColor(.blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)

                Button(action: { viewModel.copyToken() }) {
                    Image(systemName: "doc.on.doc.fill")
                        .foregroundColor(.blue)
                }
            }

            Text(
                "Token compartilhado com o cliente\npara verificação do pedido"
            )
            .font(.caption)
            .foregroundColor(.gray)
            .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5)
        .padding(.horizontal)
    }

    // MARK: - Share
    private var shareSection: some View {
        ShareLink(
            item:
                "Pedido \(viewModel.shortOrderId) - Token: \(viewModel.tokenCode) - \(viewModel.formattedAmount)"
        ) {
            HStack {
                Image(systemName: "square.and.arrow.up.fill")
                Text("Compartilhar")
            }
            .fontWeight(.medium)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .padding(.horizontal)
    }
}

// MARK: - Info Row
struct InfoRowView: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    GenerateQrCodeView(
        orderId: "ORD123456",
        customerEmail: "cliente@email.com",
        customerId: "user123",
        amount: 35.90,
        date: Date()
    )
}
