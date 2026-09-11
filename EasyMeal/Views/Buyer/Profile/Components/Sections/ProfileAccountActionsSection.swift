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
            SectionHeader(title: "Conta", icon: AppIcons.Business.personCircle)
            
            VStack(spacing: 0) {
                AccountActionRow(
                    icon: AppIcons.Navigation.edit,
                    title: "Editar Perfil",
                    color: .appAccent,
                    action: onEditProfile
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: AppIcons.Navigation.settings,
                    title: "Configurações",
                    color: AppColors.Accent.disabled,
                    action: onSettings
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: AppIcons.Status.question,
                    title: "Ajuda e Suporte",
                    color: AppColors.Accent.prepared,
                    action: { /* Implementar */ }
                )
                
                Divider()
                    .padding(.leading, 56)
                
                AccountActionRow(
                    icon: AppIcons.Status.info,
                    title: "Sobre o EasyMeal",
                    color: AppColors.Accent.secondary,
                    action: { /* Implementar */ }
                )
            }
            .background(Color.appCardBackground)
            .cornerRadius(16)
            .shadow(color: AppColors.Accent.black, radius: 8, x: 0, y: 2)
            
            VStack(spacing: 12) {
                DangerButton(
                    icon: AppIcons.Navigation.logout,
                    title: "Sair da Conta",
                    style: .light,
                    action: onLogout
                )
                
                DangerButton(
                    icon: AppIcons.Business.trash,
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
