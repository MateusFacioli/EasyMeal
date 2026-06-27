//
//  ProfileAccountActionsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//


import SwiftUI

struct ProfileAccountActionsSection: View {
    let onEditProfile: () -> Void
    let onSettings: () -> Void
    let onLogout: () -> Void
    let onDeleteAccount: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Conta", icon: "person.crop.circle.fill")
            
            VStack(spacing: 0) {
                AccountActionRow(
                    icon: "pencil.circle.fill",
                    title: "Editar Perfil",
                    color: .appAccent,
                    action: onEditProfile
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: "gearshape.fill",
                    title: "Configurações",
                    color: .gray,
                    action: onSettings
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: "questionmark.circle.fill",
                    title: "Ajuda e Suporte",
                    color: .purple,
                    action: { /* Implementar */ }
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: "info.circle.fill",
                    title: "Sobre o EasyMeal",
                    color: .appSuccess,
                    action: { /* Implementar */ }
                )
            }
            .background(Color.appCardBackground)
            .cornerRadius(16)
            .shadow(color: AppColors.Card.shadow, radius: 8, x: 0, y: 2)
            
            VStack(spacing: 12) {
                DangerButton(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Sair da Conta",
                    style: .light,
                    action: onLogout
                )
                
                DangerButton(
                    icon: "trash",
                    title: "Excluir Conta",
                    style: .veryLight,
                    action: onDeleteAccount
                )
            }
            .padding(.top, 8)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}

// MARK: - Danger Button Styles
enum DangerButtonStyle {
    case light, veryLight
    
    var opacity: Double {
        switch self {
        case .light: return 0.08
        case .veryLight: return 0.05
        }
    }
}

struct DangerButton: View {
    let icon: String
    let title: String
    let style: DangerButtonStyle
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.appDanger)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.appDanger.opacity(style.opacity))
            .cornerRadius(12)
        }
    }
}
