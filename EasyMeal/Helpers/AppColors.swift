//
//  AppColors.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI

// MARK: - Paleta de Cores do App (baseada no estudo de cores)
struct AppColors {
    
    struct Brand {
        /// Laranja Principal (Base do Logo) - Cor do apetite, energia e ação
        static let primaryOrange = Color(hex: "#F58220")
        
        /// Laranja Claro (Brilho Superior) - Highlight do logo
        static let lightOrange = Color(hex: "#FFA54F")
        
        /// Laranja Escuro (Sombra Inferior) - Profundidade do logo
        static let darkOrange = Color(hex: "#C05A0A")
        
        /// Branco Principal (Fundo) - Limpeza e minimalismo
        static let white = Color(hex: "#FFFFFF")
        
        /// Cinza Muito Claro (Sombra do fundo)
        static let lightGray = Color(hex: "#F2F2F2")
        
        /// Cinza Médio (Borda do ícone)
        static let mediumGray = Color(hex: "#E0E0E0")
        
        /// Sombra Profunda (Base do ícone)
        static let deepGray = Color(hex: "#B3B3B3")
    }
    
    struct Analogous {
        /// Amarelo Quente - Otimismo e clareza
        static let warmYellow = Color(hex: "#FFC107")
        
        /// Laranja-Avermelhado (Tangerina) - Energia e movimento
        static let tangerine = Color(hex: "#E64A19")
        
        /// Vermelho Alaranjado (Tomate) - Urgência e apetite
        static let tomato = Color(hex: "#D84315")
    }
    
    struct Complementary {
        /// Azul Royal - Contraste direto com o laranja
        static let royalBlue = Color(hex: "#007BFF")
        
        /// Azul Petróleo - Variação fria
        static let teal = Color(hex: "#00796B")
        
        /// Azul Cobalto - Profundidade
        static let cobaltBlue = Color(hex: "#0047AB")
    }
    
    struct SplitComplementary {
        /// Ciano (Azul Esverdeado) - Equilíbrio moderno
        static let cyan = Color(hex: "#00BCD4")
        
        /// Índigo (Azul Violeta) - Sofisticação
        static let indigo = Color(hex: "#3F51B5")
    }
    
    struct SystemGray {
        /// Cinza neutro (#8E8E93) - Texto secundário, ícones desabilitados
        static let gray = Color(.systemGray)
           
        /// Cinza claro (#AEAEB2 light / #636366 dark) - Elementos secundários
        static let gray2 = Color(.systemGray2)
        
        /// Cinza mais claro (#C7C7CC light / #48484A dark) - Bordas sutis
        static let gray3 = Color(.systemGray3)
           
        /// Cinza claro (#D1D1D6 light / #3A3A3C dark) - Separadores
        static let gray4 = Color(.systemGray4)
           
        /// Cinza muito claro (#E5E5EA light / #2C2C2E dark) - Fundos agrupados
        static let gray5 = Color(.systemGray5)
           
        /// Cinza mais claro (#F2F2F7 light / #1C1C1E dark) - Fundo de campos
        static let gray6 = Color(.systemGray6)
    }
    
    struct Background {
        /// Fundo agrupado (cinza claro no light mode, preto no dark)
        static let primary = Color(.systemGroupedBackground)
        
        /// Fundo padrão (branco no light mode, preto no dark)
        static let secondary = Color(.systemBackground)
        
        /// Fundo terciário (cards secundários)
        static let tertiary = Color(.secondarySystemGroupedBackground)
        
        /// Fundo de cards
        static let card = Color(.systemBackground)
        
        /// Gradientes de fundo (para gráficos e badges)
        static let gradientBlue = Color.blue.opacity(0.3)
        static let gradientGreen = Color.green.opacity(0.3)
        static let gradientOrange = Color.orange.opacity(0.3)
        static let gradientYellow = Color.yellow.opacity(0.3)
        static let gradientRed = Color.red.opacity(0.3)
        static let gradientPurple = Color.purple.opacity(0.3)
        static let gradientGray = Color.gray.opacity(0.3)
    }
    
    struct Accent {
        /// Azul principal (equivalente a Color.accentColor)
        static let primary = Color(hex: "#007BFF")
        
        /// Verde sucesso
        static let secondary = Color.green
        
        /// Laranja do app (brand)
        static let tertiary = Color(hex: "#F58220")
        
        /// Amarelo warning
        static let warning = Color(hex: "#FFC107")
        
        /// Vermelho danger
        static let danger = Color.red
        
        /// Ciano info
        static let info = Color(hex: "#00BCD4")
        
        /// Roxo preparado
        static let prepared = Color.purple
        
        /// Cinza desabilitado
        static let disabled = Color.gray
        
        /// Sem cor
        static let noColor = Color.clear
        
        /// Branco
        static let white = Color.white
        
        /// Preto
        static let black = Color.black
    }
    
    struct Text {
        /// Texto principal (equivalente a .primary)
        static let primary = Color.primary
        
        /// Texto secundário (equivalente a .secondary)
        static let secondary = Color.secondary
        
        /// Texto de link
        static let link = Color(hex: "#007BFF")
        
        /// Texto sobre fundo escuro
        static let inverse = Color.white
    }

    struct Status {
        static let online = Color.green
        static let offline = Color.gray
        static let pending = Color(hex: "#FFC107")       // Amarelo
        static let confirmed = Color(hex: "#007BFF")     // Azul
        static let preparing = Color(hex: "#3F51B5")     // Índigo
        static let ready = Color(hex: "#00BCD4")         // Ciano
        static let delivered = Color.black
        static let cancelled = Color(hex: "#D84315")     // Tomate
    }
    
    struct Shadow {
        /// Sombra suave para cards
        static let soft = Color.black.opacity(0.05)
        
        /// Sombra média para elementos elevados
        static let medium = Color.black.opacity(0.1)
        
        /// Sombra forte para modais
        static let strong = Color.black.opacity(0.2)
        
        /// Sombra do logo (laranja suave)
        static let brand = Color(hex: "#F58220").opacity(0.3)
    }
    
    struct Gradients {
        /// Gradiente azul (comerciante)
        static let header = LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#007BFF"),
                Color(hex: "#007BFF").opacity(0.7),
                Color(hex: "#007BFF").opacity(0.3)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Gradiente laranja (cliente)
        static let splash = LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#F58220"),
                Color(hex: "#F58220").opacity(0.7),
                Color(hex: "#FFC107").opacity(0.6)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Gradiente do card
        static let card = LinearGradient(
            gradient: Gradient(colors: [Color.white, Color(hex: "#007BFF").opacity(0.02)]),
            startPoint: .top,
            endPoint: .bottom
        )
        
        /// Gradiente 3D do logo (brilho → base)
        static let logo3D = LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#FFA54F"),
                Color(hex: "#F58220"),
                Color(hex: "#C05A0A")
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        
        /// Gradiente de fundo do splash
        static let splashBackground = LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#F58220").opacity(0.3),
                Color(hex: "#FFC107").opacity(0.1),
                Color.white
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension Color {
    // Background
    static let appBackground = AppColors.Background.primary
    static let appCardBackground = AppColors.Background.card
    static let appSecondaryBackground = AppColors.Background.secondary
    
    // Accent
    static let appAccent = AppColors.Accent.primary
    static let appSuccess = AppColors.Accent.secondary
    static let appDanger = AppColors.Accent.danger
    static let appWarning = AppColors.Accent.warning
    static let appBrand = AppColors.Brand.primaryOrange
    
    // Text
    static let appTextPrimary = AppColors.Text.primary
    static let appTextSecondary = AppColors.Text.secondary
    static let appTextInverse = AppColors.Text.inverse
    
    // Status
    static let appOnline = AppColors.Status.online
    static let appOffline = AppColors.Status.offline
    static let appPending = AppColors.Status.pending
    static let appConfirmed = AppColors.Status.confirmed
    static let appPreparing = AppColors.Status.preparing
    static let appReady = AppColors.Status.ready
    static let appDelivered = AppColors.Status.delivered
    static let appCancelled = AppColors.Status.cancelled
}

extension Color {
    /// Inicializa uma cor a partir de uma string hexadecimal (ex: "#F58220")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
