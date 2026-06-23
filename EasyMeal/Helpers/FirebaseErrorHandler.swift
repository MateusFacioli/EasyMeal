//
//  FirebaseErrorHandler.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/06/26.
//

import Foundation
import FirebaseAuth
import FirebaseDatabase

struct FirebaseErrorHandler {
    
    static func handle(_ error: Error, context: String = "") -> String {
        let nsError = error as NSError
        
        // Erros do Firebase Auth
        if let authError = error as? AuthErrorCode {
            return handleAuthError(authError)
        }
        
        // Erros do Realtime Database
        if nsError.domain == "DatabaseService" || nsError.domain.hasPrefix("FIRDatabase") {
            return handleDatabaseError(nsError, context: context)
        }
        
        // Erro de rede
        if nsError.domain == NSURLErrorDomain {
            return "Erro de conexão. Verifique sua internet e tente novamente."
        }
        
        // Erro de decodificação
        if error is DecodingError {
            print("❌ Decoding Error in \(context): \(error)")
            return "Erro ao processar dados. Tente novamente."
        }
        
        print("❌ Unhandled Error in \(context): \(error)")
        return "Ocorreu um erro inesperado. Tente novamente."
    }
    
    private static func handleAuthError(_ code: AuthErrorCode) -> String {
        switch code {
        case .emailAlreadyInUse:
            return "Este email já está cadastrado."
        case .invalidEmail:
            return "Email inválido."
        case .wrongPassword:
            return "Senha incorreta."
        case .userNotFound:
            return "Usuário não encontrado."
        case .networkError:
            return "Erro de conexão. Verifique sua internet."
        case .weakPassword:
            return "Senha muito fraca. Use pelo menos 6 caracteres."
        case .requiresRecentLogin:
            return "Por segurança, faça login novamente antes de continuar."
        case .tooManyRequests:
            return "Muitas tentativas. Aguarde um momento e tente novamente."
        case .userDisabled:
            return "Esta conta foi desativada."
        default:
            return "Erro de autenticação: \(code.rawValue)"
        }
    }
    
    private static func handleDatabaseError(_ error: NSError, context: String) -> String {
        switch error.code {
        case 1: // Permission denied
            print("⚠️ Permission denied at: \(context)")
            return "Você não tem permissão para acessar estes dados."
        case -1: // No data found
            print("ℹ️ No data found at: \(context)")
            return "Dados não encontrados."
        default:
            return "Erro no banco de dados. Tente novamente."
        }
    }
}
