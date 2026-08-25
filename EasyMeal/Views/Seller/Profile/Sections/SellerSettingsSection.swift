//
//  SellerSettingsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//

import SwiftUI

struct SellerSettingsSection: View {
    let onEditProfile: () -> Void
    let onSettings: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Configurações", icon: "gearshape.fill")
            
            VStack(spacing: 0) {
                SettingsRow(icon: "person.crop.circle.fill", title: "Editar Perfil", color: .blue, action: onEditProfile)
                Divider().padding(.leading, 56)
                SettingsRow(icon: "bell.fill", title: "Notificações", color: .orange, action: onSettings)
                Divider().padding(.leading, 56)
                SettingsRow(icon: "creditcard.fill", title: "Pagamentos", color: .green, action: {})
                Divider().padding(.leading, 56)
                SettingsRow(icon: "questionmark.circle.fill", title: "Ajuda e Suporte", color: .purple, action: {})
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: AppColors.Card.shadow, radius: 8, y: 2)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
