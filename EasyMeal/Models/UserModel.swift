//
//  UserModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 06/02/26.
//

import Foundation

struct UserModel: Identifiable, Codable, Equatable  {
    var id: String = UUID().uuidString //l86NBLa2TQdAiNjawhcF61m2HOf1
    var email: String //cli1@gmail.com
    var name: String //Cliente 1
    var cpf_cnpj: String //43719009840
    var phone: String // 19971471300
    var address: String? // rua 1, eeee
    var userType: UserType //buyer
    var isPhoneVerified: Bool = false //false
    var profileImageURL: String? // -
    var createdAt: Date = Date() // 1772591244.9124122 arrumar esse
    var fcmToken: String? // -
    
    // Propriedades computadas
    var isSeller: Bool { return userType == .seller }
    var isBuyer: Bool { return userType == .buyer }
    
    var formattedDocument: String {
        if userType == .seller {
            return Validators.formatCNPJ(cpf_cnpj)
        } else {
            return Validators.formatCPF(cpf_cnpj)
        }
    }
    
    var formattedPhone: String {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if numbers.count == 11 {
            return "(\(numbers.prefix(2))) \(numbers.dropFirst(2).prefix(5))-\(numbers.dropFirst(7))"
        } else if numbers.count == 10 {
            return "(\(numbers.prefix(2))) \(numbers.dropFirst(2).prefix(4))-\(numbers.dropFirst(6))"
        }
        return phone
    }
    
    static func == (lhs: UserModel, rhs: UserModel) -> Bool {
           return lhs.id == rhs.id &&
                  lhs.email == rhs.email &&
                  lhs.name == rhs.name &&
                  lhs.userType == rhs.userType
    }
    
    enum CodingKeys: String, CodingKey {
        case id, email, name, cpf_cnpj, phone, address, userType
        case isPhoneVerified, profileImageURL, createdAt, fcmToken
    }
}
