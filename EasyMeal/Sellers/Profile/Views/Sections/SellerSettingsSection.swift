//
//  SellerSettingsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//

import SwiftUI

struct SellerSettingsSection: View {
    let onEditProfile: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            VStack(spacing: 0) {
                SettingsRow(icon: AppIcons.Business.personCircle, title: "Editar Perfil", color: AppColors.Accent.primary, action: onEditProfile)
                Divider().padding(.leading, 56)
                SettingsRow(icon: AppIcons.Payment.creditCard, title: "Pagamentos", color: AppColors.Accent.secondary, action: {})
                Divider().padding(.leading, 56)
                SettingsRow(icon: AppIcons.Status.question, title: "Ajuda e Suporte", color: AppColors.Accent.prepared, action: {})
            }
            .background(AppColors.Background.primary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
