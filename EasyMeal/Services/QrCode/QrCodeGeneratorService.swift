//
//  QrCodeGeneratorService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import UIKit
import CoreImage.CIFilterBuiltins

protocol QRCodeGeneratorServiceProtocol {
    func generateQRCode(from data: String) -> UIImage?
}

class QRCodeGeneratorService: QRCodeGeneratorServiceProtocol {
    static let shared = QRCodeGeneratorService()
    
    private init() {
        
    }
    
    func generateQRCode(from data: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(data.utf8)
        filter.correctionLevel = "M"
        
        guard let outputImage = filter.outputImage else { return nil }
        
        let context = CIContext()
        let scale = UIScreen.main.scale * 100
        
        guard let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
}
