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
        .background(AppColors.Background.primary)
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
                Image(systemName: AppIcons.Navigation.close)
                    .font(.title2)
                    .foregroundColor(AppColors.Accent.disabled)
            }
        }
        .padding(.horizontal)
        .padding(.top)
    }

    // MARK: - Order Info
    private var orderInfoSection: some View {
        VStack(spacing: 8) {
            InfoRowView(
                icon: AppIcons.TabBar.profile,
                title: "Cliente",
                value: viewModel.maskedEmail
            )
            InfoRowView(
                icon: AppIcons.Misc.number,
                title: "Pedido",
                value: viewModel.shortOrderId
            )
            InfoRowView(
                icon: AppIcons.Payment.dollar,
                title: "Valor",
                value: viewModel.formattedAmount
            )
            InfoRowView(
                icon: AppIcons.Document.calendarIcon,
                title: "Data",
                value: viewModel.formattedDate
            )
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .padding(.horizontal)
    }

    // MARK: - QR Code
    private var qrCodeSection: some View {
        VStack(spacing: 16) {
            Text("Apresente este QR Code ao cliente")
                .font(.subheadline).foregroundColor(AppColors.Accent.disabled)

            if let image = viewModel.qrCodeImage {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .padding()
                    .background(AppColors.Accent.white)
                    .cornerRadius(10)
                    .shadow(color: AppColors.Accent.black, radius: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.Background.gradientBlue, lineWidth: 2)
                    )
            } else {
                ProgressView()
                    .frame(width: 250, height: 250)
            }

            Text(
                "O cliente deve escanear este QR Code\npara confirmar o pagamento"
            )
            .font(.caption)
            .foregroundColor(AppColors.Accent.disabled)
            .multilineTextAlignment(.center)
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.black, radius: 5)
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
                    .foregroundColor(AppColors.Accent.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(AppColors.Background.gradientBlue)
                    .cornerRadius(10)

                Button(action: { viewModel.copyToken() }) {
                    Image(systemName: AppIcons.Misc.copy)
                        .foregroundColor(AppColors.Accent.primary)
                }
            }

            Text(
                "Token compartilhado com o cliente\npara verificação do pedido"
            )
            .font(.caption)
            .foregroundColor(AppColors.Accent.disabled)
            .multilineTextAlignment(.center)
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.black, radius: 5)
        .padding(.horizontal)
    }

    // MARK: - Share
    private var shareSection: some View {
        ShareLink(
            item:
                "Pedido \(viewModel.shortOrderId) - Token: \(viewModel.tokenCode) - \(viewModel.formattedAmount)"
        ) {
            HStack {
                Image(systemName: AppIcons.Navigation.share)
                Text("Compartilhar")
            }
            .fontWeight(.medium)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppColors.Accent.primary)
            .foregroundColor(AppColors.Accent.white)
            .cornerRadius(10)
        }
        .padding(.horizontal)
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
