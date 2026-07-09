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
        .background(Color.black)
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
                .foregroundColor(.white)
            Spacer()
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.black)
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
                .stroke(Color.green, lineWidth: 3)
                .frame(width: 250, height: 250)
        }
    }
    
    private var scanInfoView: some View {
        VStack(spacing: 8) {
            Text("Posicione o QR Code dentro da moldura")
                .font(.subheadline)
                .foregroundColor(.white)
            
            if viewModel.scannedCode != nil {
                HStack {
                    Image(systemName: viewModel.isValidToken ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(viewModel.isValidToken ? .green : .red)
                    Text(viewModel.isValidToken ? "Token válido!" : "Token inválido!")
                        .foregroundColor(viewModel.isValidToken ? .green : .red)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.black.opacity(0.7))
                .cornerRadius(10)
            }
            
            Button(action: { viewModel.resetScan() }) {
                Text("Escanear Novamente")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Permission Denied
    private var permissionDeniedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "camera.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("Acesso à Câmera Negado")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text("Para escanear QR Codes, permita o acesso à câmera nas configurações.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }) {
                HStack { Image(systemName: "gearshape.fill"); Text("Abrir Configurações") }
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            Spacer()
        }
        .background(Color.black.opacity(0.9))
    }
    
    // MARK: - Permission Request
    private var permissionRequestView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "qrcode.viewfinder")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            Text("Permissão Necessária")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text("Precisamos acessar sua câmera para escanear o QR Code.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: { viewModel.requestPermission() }) {
                HStack { Image(systemName: "camera.fill"); Text("Permitir Acesso") }
                    .fontWeight(.medium)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            Spacer()
        }
        .background(Color.black.opacity(0.9))
    }
}

#Preview {
    ReadQrCodeView()
}
