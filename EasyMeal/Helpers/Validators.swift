//
//  Validators.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import Foundation

struct Validators {
    
    // MARK: - Email Validation
    static func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Z0-9a-z-]+\\.[A-Za-z.-]+[A-Za-z]{1,64}"
        let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    // MARK: - CPF Validation
    static func isValidCPF(_ cpf: String) -> Bool {
        let numbers = cpf.compactMap({ Int(String($0)) })
        guard numbers.count == 11 && Set(numbers).count != 1 else {
            return false
        }
        
        func digitCalculator(_ slice: ArraySlice<Int>) -> Int {
            var number = slice.count + 2
            let digit = 11 - slice.reduce(into: 0) {
                number -= 1
                $0 += $1 * number
            } % 11
            return digit > 9 ? 0 : digit
        }
        
        let dv1 = digitCalculator(numbers.prefix(9))
        let dv2 = digitCalculator(numbers.prefix(10))
        return dv1 == numbers[9] && dv2 == numbers[10]
    }
    
    // MARK: - CNPJ Validation
    static func isValidCNPJ(_ cnpj: String) -> Bool {
        let numbers = cnpj.compactMap({ Int(String($0)) })
        guard numbers.count == 14 && Set(numbers).count != 1 else {
            return false
        }
        
        func digitCalculator(_ slice: ArraySlice<Int>) -> Int {
            var number = 1
            let digit = 11 - slice.reversed().reduce(into: 0) {
                number += 1
                $0 += $1 * number
                if number == 9 { number = 1 }
            } % 11
            return digit > 9 ? 0 : digit
        }
        
        let dv1 = digitCalculator(numbers.prefix(12))
        let dv2 = digitCalculator(numbers.prefix(13))
        return dv1 == numbers[12] && dv2 == numbers[13]
    }
    
    // MARK: - Document Validation
    static func isValidDocument(_ document: String) -> Bool {
        return isValidCPF(document) || isValidCNPJ(document)
    }
    
    // MARK: - Phone Validation
    static func isValidPhone(_ phone: String) -> Bool {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        return numbers.count == 10 || numbers.count == 11
    }
    
    static func isValidCellPhone(_ phone: String) -> Bool {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        return numbers.count == 11 && numbers.dropFirst(2).first == "9"
    }
    
    static func isValidLandline(_ phone: String) -> Bool {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard numbers.count == 10 else { return false }
        let firstDigit = numbers.dropFirst(2).first
        return firstDigit != "0" && firstDigit != "1"
    }
    
    static func validatePhone(_ phone: String) -> (isValid: Bool, error: String?) {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        
        // Vazio
        if numbers.isEmpty {
            return (false, "Digite o telefone")
        }
        
        // Caracteres inválidos
        if numbers.count != phone.filter({ $0.isNumber }).count {
            return (false, "Digite apenas números")
        }
        
        // Tamanho mínimo
        if numbers.count < 10 {
            return (false, "Telefone incompleto")
        }
        
        // Tamanho máximo
        if numbers.count > 11 {
            return (false, "Máximo 11 dígitos")
        }
        
        // DDD
        let ddd = Int(numbers.prefix(2)) ?? 0
        if ddd < 11 || ddd > 99 {
            return (false, "DDD inválido (11-99)")
        }
        
        // Celular deve começar com 9
        if numbers.count == 11 {
            let firstDigit = numbers.dropFirst(2).first
            if firstDigit != "9" {
                return (false, "Celular deve começar com 9")
            }
        }
        
        // Telefone fixo não pode começar com 0 ou 1
//        if numbers.count == 10 {
//            let firstDigit = numbers.dropFirst(2).first
//            if firstDigit == "0" || firstDigit == "1" {
//                return (false, "Número inválido")
//            }
//        }
        
        return (true, nil)
    }
    
    static func extractNumbers(from phone: String) -> String {
        return phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }
    
    // MARK: - Formatting Methods
    static func formatCPF(_ cpf: String) -> String {
        let numbers = cpf.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard numbers.count == 11 else { return cpf }
        
        let formatter = TextFormatter(
            textPattern: "###.###.###-##",
            patternSymbol: "#"
        )
        return formatter.format(numbers)
    }
    
    static func formatCNPJ(_ cnpj: String) -> String {
        let numbers = cnpj.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard numbers.count == 14 else { return cnpj }
        
        let formatter = TextFormatter(
            textPattern: "##.###.###/####-##",
            patternSymbol: "#"
        )
        return formatter.format(numbers)
    }
    
    static func formatDocument(_ document: String) -> String {
        let numbers = document.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if numbers.count == 11 {
            return formatCPF(numbers)
        } else if numbers.count == 14 {
            return formatCNPJ(numbers)
        }
        return document
    }
    
    // MARK: - Phone Formatting
    static func formatCellphone(_ phone: String) -> String {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let formatter = TextFormatter(textPattern: "### ## #####-####", patternSymbol: "#")
        return formatter.format(numbers)
    }
    
    static func formatLocalCellphone(_ phone: String) -> String {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let formatter = TextFormatter(textPattern: "(##) #####-####", patternSymbol: "#")
        return formatter.format(numbers)
    }
    
    static func formatInternationalCellphone(_ phone: String) -> String {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let formatter = TextFormatter(textPattern: "###############", patternSymbol: "#")
        return formatter.format(numbers)
    }
    
    static func formatPhone(_ phone: String) -> String {
        let numbers = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        
        switch numbers.count {
        case 0...2:
            return numbers
        case 3...6:
            let ddd = numbers.prefix(2)
            let rest = numbers.dropFirst(2)
            return "(\(ddd)) \(rest)"
        case 7...11:
            let ddd = numbers.prefix(2)
            let prefixEnd = numbers.count - 4
            let first = numbers.dropFirst(2).prefix(prefixEnd - 2)
            let last = numbers.suffix(4)
            return "(\(ddd)) \(first)-\(last)"
        default:
            return String(numbers.prefix(11))
        }
    }
    
    // MARK: - Obfuscated Formatting
    static func obfuscateCPF(_ cpf: String) -> String {
        let numbers = cpf.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard numbers.count == 11 else { return cpf }
        
        let formatter = TextFormatter(
            textPattern: "***.###.###-**",
            patternSymbol: "#"
        )
        return formatter.format(numbers)
    }
    
    static func obfuscateCNPJ(_ cnpj: String) -> String {
        let numbers = cnpj.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard numbers.count == 14 else { return cnpj }
        
        let formatter = TextFormatter(
            textPattern: "**.###.###/****-**",
            patternSymbol: "#"
        )
        return formatter.format(numbers)
    }
    
    static func obfuscateDocument(_ document: String) -> String {
        let numbers = document.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if numbers.count == 11 {
            return obfuscateCPF(numbers)
        } else if numbers.count == 14 {
            return obfuscateCNPJ(numbers)
        }
        return document
    }
    
    // MARK: - Email Obfuscation
    static func obfuscateEmail(_ email: String) -> String {
        let components = email.components(separatedBy: "@")
        guard components.count == 2 else { return email }
        
        let username = components[0]
        let domain = components[1]
        
        let maskedUsername = obfuscatePart(username, maxAsterisks: 3)
        if let dotIndex = domain.firstIndex(of: ".") {
            let domainName = String(domain[domain.startIndex..<dotIndex])
            let tld = String(domain[dotIndex...])
            let maskedDomain = obfuscatePart(domainName, maxAsterisks: 2)
            return "\(maskedUsername)@\(maskedDomain)\(tld)"
        }
        return "\(maskedUsername)@\(domain)"
    }
    
    // MARK: - Helper Methods
    private static func obfuscatePart(_ part: String, maxAsterisks: Int) -> String {
        guard part.count > 2 else { return part }
        let asteriskCount = min(part.count - 2, maxAsterisks)
        return "\(part.prefix(1))\(String(repeating: "*", count: asteriskCount))\(part.suffix(1))"
    }
    
    static func characterAt(_ string: String, _ index: Int) -> Character? {
        guard index < string.count else { return nil }
        return string[string.index(string.startIndex, offsetBy: index)]
    }
}

// MARK: - TextFormatter (mantido igual)
public protocol TextFormatterProtocol {
    func format(_ unformatted: String) -> String
    func unformat(_ formatted: String) -> String
}

open class TextFormatter: TextFormatterProtocol {
    public let textPattern: String
    public let patternSymbol: Character
    
    public init(
        textPattern: String,
        patternSymbol: Character = TextFormatterConstants.defaultPatternSymbol
    ) {
        self.textPattern = textPattern
        self.patternSymbol = patternSymbol
    }
    
    public func format(_ unformatted: String) -> String {
        var formatted = String()
        var unformattedIndex = 0
        var patternIndex = 0
        
        while patternIndex < textPattern.count && unformattedIndex < unformatted.count {
            guard let patternCharacter = textPattern.characterAt(patternIndex) else { break }
            if patternCharacter == patternSymbol {
                if let unformattedCharacter = unformatted.characterAt(unformattedIndex) {
                    formatted.append(unformattedCharacter)
                }
                unformattedIndex += 1
            } else {
                formatted.append(patternCharacter)
            }
            patternIndex += 1
        }
        return formatted
    }
    
    public func unformat(_ formatted: String) -> String {
        var unformatted = String()
        var formattedIndex = 0
        
        while formattedIndex < formatted.count {
            if let formattedCharacter = formatted.characterAt(formattedIndex) {
                if formattedIndex >= textPattern.count {
                    unformatted.append(formattedCharacter)
                } else if formattedCharacter != textPattern.characterAt(formattedIndex) {
                    unformatted.append(formattedCharacter)
                }
                formattedIndex += 1
            }
        }
        return unformatted
    }
}

public struct TextFormatterConstants {
    public static let defaultPatternSymbol: Character = "#"
}

// MARK: - String Extension para CharacterAt (necessário para TextFormatter)
extension String {
    func characterAt(_ index: Int) -> Character? {
        guard index < count else { return nil }
        return self[self.index(startIndex, offsetBy: index)]
    }
}
