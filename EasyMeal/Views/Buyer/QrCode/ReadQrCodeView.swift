//
//  ReadQrCodeView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import SwiftUI

struct ReadQrCodeView: View {
    @StateObject private var viewModel = QRScannerViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            if viewModel.isAuthorized {
                cameraPreviewView
            } else if viewModel.isDenied {
                permissionDeniedView
            } else {
                permissionRequestView
            }
        }
        .background(AppColors.Accent.black)
        .alert(viewModel.isValidToken ? "Token Válido" : "QR Code Lido", isPresented: $viewModel.showScannedAlert) {
            Button("OK") {
                viewModel.showScannedAlert = false
            }
        } message: {
            Text(viewModel.scannedMessage)
        }
        .onAppear { viewModel.checkPermissions() }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("Escanear QR Code")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.Accent.white)
            Spacer()
            Button(action: { dismiss() }) {
                Image(systemName: AppIcons.Navigation.close)
                    .font(.title2)
                    .foregroundColor(AppColors.Accent.disabled)
            }
        }
        .padding()
        .background(AppColors.Accent.black)
    }
    
    // MARK: - Camera Preview
    private var cameraPreviewView: some View {
        ZStack {
            QRCodeScannerView(viewModel: viewModel)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                scanFrameView
                Spacer()
                scanInfoView
            }
        }
    }
    
    private var scanFrameView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .stroke(AppColors.Accent.secondary, lineWidth: 3)
                .frame(width: 250, height: 250)
        }
    }
    
    private var scanInfoView: some View {
        VStack(spacing: 8) {
            Text("Posicione o QR Code dentro da moldura")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.white)
            
            if viewModel.scannedCode != nil {
                HStack {
                    Image(systemName: viewModel.isValidToken ? AppIcons.Navigation.checkmark : AppIcons.Navigation.close)
                        .foregroundColor(viewModel.isValidToken ? AppColors.Accent.secondary : AppColors.Accent.danger)
                    Text(viewModel.isValidToken ? "Token válido!" : "Token inválido!")
                        .foregroundColor(viewModel.isValidToken ? AppColors.Accent.secondary : AppColors.Accent.danger)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(AppColors.Accent.black)
                .cornerRadius(10)
            }
            
            Button(action: { viewModel.resetScan() }) {
                Text("Escanear Novamente")
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.primary)
            }
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Permission Denied
    private var permissionDeniedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: AppIcons.Business.camera)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Accent.disabled)
            Text("Acesso à Câmera Negado")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.Accent.white)
            Text("Para escanear QR Codes, permita o acesso à câmera nas configurações.")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }) {
                HStack { Image(systemName: AppIcons.Navigation.settings); Text("Abrir Configurações") }
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
            Spacer()
        }
        .background(AppColors.Accent.black)
    }
    
    // MARK: - Permission Request
    private var permissionRequestView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: AppIcons.Business.qrCodeView)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Accent.primary)
            Text("Permissão Necessária")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.Accent.white)
            Text("Precisamos acessar sua câmera para escanear o QR Code.")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: { viewModel.requestPermission() }) {
                HStack { Image(systemName: AppIcons.Business.camera); Text("Permitir Acesso") }
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
            }
            Spacer()
        }
        .background(AppColors.Accent.black)
    }
}

#Preview {
    ReadQrCodeView()
}
