//
//  AppColors.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI

struct AppColors {
    // MARK: - Background Colors
    struct Background {
        static let primary = Color(.systemGroupedBackground)
        static let secondary = Color(.systemBackground)
        static let tertiary = Color(.secondarySystemGroupedBackground)
        static let card = Color(.systemBackground)
        static let gradientStart = Color.blue
        static let gradientEnd = Color.blue.opacity(0.3)
    }
    
    // MARK: - Accent Colors
    struct Accent {
        static let primary = Color.blue
        static let secondary = Color.green
        static let tertiary = Color.orange
        static let warning = Color.yellow
        static let danger = Color.red
        static let success = Color.green
        static let info = Color.cyan
    }
    
    // MARK: - Text Colors
    struct Text {
        static let primary = Color.primary
        static let secondary = Color.secondary
        static let tertiary = Color.gray
        static let inverse = Color.white
        static let link = Color.blue
        static let disabled = Color.gray.opacity(0.5)
    }
    
    // MARK: - Card Colors
    struct Card {
        static let shadow = Color.black.opacity(0.05)
        static let border = Color.gray.opacity(0.15)
        static let overlay = Color.black.opacity(0.03)
    }
    
    // MARK: - Status Colors
    struct Status {
        static let online = Color.green
        static let offline = Color.gray
        static let pending = Color.orange
        static let confirmed = Color.blue
        static let preparing = Color.purple
        static let ready = Color.green
        static let delivered = Color.gray
        static let cancelled = Color.red
    }
    
    // MARK: - Gradient Presets
    struct Gradients {
        static let header = LinearGradient(
            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7), Color.blue.opacity(0.3)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let card = LinearGradient(
            gradient: Gradient(colors: [Color.white, Color.blue.opacity(0.02)]),
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let splash = LinearGradient(
            gradient: Gradient(colors: [
                Color.orange.opacity(0.3),
                Color.yellow.opacity(0.1),
                Color.white
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Color Extensions for App Theme
extension Color {
    // Background
    static let appBackground = AppColors.Background.primary
    static let appCardBackground = AppColors.Background.card
    static let appSecondaryBackground = AppColors.Background.secondary
    
    // Accent
    static let appAccent = AppColors.Accent.primary
    static let appSuccess = AppColors.Accent.success
    static let appDanger = AppColors.Accent.danger
    static let appWarning = AppColors.Accent.warning
    
    // Text
    static let appTextPrimary = AppColors.Text.primary
    static let appTextSecondary = AppColors.Text.secondary
    static let appTextTertiary = AppColors.Text.tertiary
    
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
