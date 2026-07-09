//
//  QRScannerViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import UIKit
import Combine

class QRScannerViewModel: ObservableObject {
    @Published var isAuthorized = false
    @Published var isDenied = false
    @Published var scannedCode: String?
    @Published var showScannedAlert = false
    @Published var scannedMessage = ""
    @Published var isValidToken = false
    
    private let cameraPermissionService: CameraPermissionServiceProtocol
    private let tokenValidator: TokenGeneratorServiceProtocol
    
    // Para validação
    var expectedOrderId: String?
    var expectedCustomerId: String?
    
    init(cameraPermissionService: CameraPermissionServiceProtocol = CameraPermissionService.shared,
         tokenValidator: TokenGeneratorServiceProtocol = TokenGeneratorService.shared) {
        self.cameraPermissionService = cameraPermissionService
        self.tokenValidator = tokenValidator
    }
    
    func checkPermissions() {
        switch cameraPermissionService.currentStatus {
        case .authorized:
            isAuthorized = true
        case .denied:
            isDenied = true
        case .notDetermined:
            break
        }
    }
    
    func requestPermission() {
        cameraPermissionService.requestPermission { [weak self] granted in
            if granted {
                self?.isAuthorized = true
            } else {
                self?.isDenied = true
            }
        }
    }
    
    func handleScannedCode(_ code: String) {
        guard scannedCode == nil else { return }
        
        scannedCode = code
        
        // Validar token se tiver dados esperados
        if let orderId = expectedOrderId, let customerId = expectedCustomerId {
            isValidToken = tokenValidator.validateToken(code, for: orderId, customerId: customerId)
            scannedMessage = isValidToken
                ? "✅ Token válido!\nPedido: #\(orderId.prefix(8))"
                : "❌ Token inválido!\nVerifique o QR Code."
        } else {
            scannedMessage = "QR Code detectado!\n\n\(code)"
        }
        
        showScannedAlert = true
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(isValidToken ? .success : .error)
    }
    
    func resetScan() {
        scannedCode = nil
        isValidToken = false
    }
}
