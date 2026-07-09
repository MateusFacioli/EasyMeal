//
//  TokenGeneratorService.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/07/26.
//

import Foundation

protocol TokenGeneratorServiceProtocol {
    func generateToken(for orderId: String, customerId: String) -> String
    func validateToken(_ token: String, for orderId: String, customerId: String) -> Bool
}

class TokenGeneratorService: TokenGeneratorServiceProtocol {
    static let shared = TokenGeneratorService()
    
    private init() {}
    
    /// Gera um token único baseado no pedido e cliente
    func generateToken(for orderId: String, customerId: String) -> String {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // Sem caracteres ambíguos (0,O,1,I)
        let randomPart = String((0..<6).map { _ in chars.randomElement()! })
        
        // Hash simples do orderId + customerId para consistência
        let hash = String((orderId + customerId).hashValue).prefix(2)
        
        return "\(randomPart)\(hash)".uppercased()
    }
    
    /// Valida se o token corresponde ao pedido
    func validateToken(_ token: String, for orderId: String, customerId: String) -> Bool {
        let expectedHash = String((orderId + customerId).hashValue).prefix(2)
        return token.suffix(2).uppercased() == expectedHash.uppercased()
    }
}
