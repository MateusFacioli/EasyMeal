//
//  GenerateQrCodeViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import SwiftUI
import Combine

class GenerateQrCodeViewModel: ObservableObject {
    @Published var qrCodeImage: UIImage?
    @Published var tokenCode: String = ""
    @Published var qrDataString: String = ""
    
    let orderId: String
    let customerEmail: String
    let customerId: String
    let amount: Double
    let date: Date
    
    private let tokenGenerator: TokenGeneratorServiceProtocol
    private let qrCodeGenerator: QRCodeGeneratorServiceProtocol
    
    init(orderId: String, customerEmail: String, customerId: String, amount: Double, date: Date, tokenGenerator: TokenGeneratorServiceProtocol = TokenGeneratorService.shared, qrCodeGenerator: QRCodeGeneratorServiceProtocol = QRCodeGeneratorService.shared) {
        self.orderId = orderId
        self.customerEmail = customerEmail
        self.customerId = customerId
        self.amount = amount
        self.date = date
        self.tokenGenerator = tokenGenerator
        self.qrCodeGenerator = qrCodeGenerator
    }
    
    func generate() {
        tokenCode = tokenGenerator.generateToken(for: orderId, customerId: customerId)
        qrDataString = "\(customerEmail)|\(customerId)|\(orderId)|\(amount)|\(date.timeIntervalSince1970)|\(tokenCode)"
        qrCodeImage = qrCodeGenerator.generateQRCode(from: qrDataString)
    }
    
    var maskedEmail: String {
        Validators.obfuscateEmail(customerEmail)
    }
    
    var formattedAmount: String {
        amount.formatted(.currency(code: "BRL"))
    }
    
    var shortOrderId: String {
        "#\(String(orderId.prefix(8)))"
    }
    
    var formattedDate: String {
        date.formatted(date: .abbreviated, time: .shortened)
    }
    
    var shareMessage: String {
        "Pedido \(shortOrderId) - Token: \(tokenCode) - \(formattedAmount)"
    }
    
    func copyToken() {
        UIPasteboard.general.string = tokenCode
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
