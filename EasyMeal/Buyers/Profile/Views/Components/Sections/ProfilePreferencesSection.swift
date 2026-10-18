//
//  ProfilePreferencesSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfilePreferencesSection: View {
    let searchRadius: Double
    let notificationsEnabled: Bool
    let preferredPayment: String?
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Preferências", icon: AppIcons.Misc.filter)
            
            VStack(spacing: 0) {
                PreferenceRow(
                    icon: AppIcons.Location.currentLocation,
                    title: "Raio de Busca",
                    value: formatRadius(searchRadius),
                    color: .appAccent
                )
                
                Divider()
                    .padding(.leading, 56)
                
                PreferenceRow(
                    icon: AppIcons.Communication.bell,
                    title: "Notificações",
                    value: notificationsEnabled ? "Ativadas" : "Desativadas",
                    color: notificationsEnabled ? .appSuccess : .appTextSecondary
                )
                
                Divider()
                    .padding(.leading, 56)
                
                PreferenceRow(
                    icon: AppIcons.Payment.creditCard,
                    title: "Pagamento",
                    value: preferredPayment ?? "Não definido",
                    color: .appWarning
                )
            }
            .background(Color.appCardBackground)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
    
    private func formatRadius(_ radius: Double) -> String {
        if radius >= 1000 {
            return String(format: "%.1f km", radius / 1000)
        }
        return "\(Int(radius)) m"
    }
}
