//
//  SellerInfoSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//


import SwiftUI

struct SellerInfoSection: View {
    let seller: Seller?
    let onEditProfile: () -> Void
    let onLocationSetup: () -> Void
    let onScheduleSetup: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            SectionHeader(title: "Informações do Negócio", icon: "building.2.fill")
            
            VStack(spacing: 0) {
                InfoCardRow(
                    icon: "text.alignleft",
                    title: "Descrição",
                    value: seller?.safeDescription ?? "Adicione uma descrição",
                    action: onEditProfile
                )
                
                Divider().padding(.leading, 56)
                
                LocationInfoRow(
                    location: seller?.currentLocation,
                    action: onLocationSetup
                )
                
                Divider().padding(.leading, 56)
                
                InfoCardRow(
                    icon: "calendar.badge.clock",
                    title: "Horários",
                    value: (seller?.hasSchedules ?? false) ? "Horários configurados" : "Não configurados",
                    action: onScheduleSetup
                )
                
                Divider().padding(.leading, 56)
                
                InfoCardRow(
                    icon: "menucard.fill",
                    title: "Cardápio",
                    value: (seller?.hasMenu ?? false) ? "Cardápio ativo" : "Não configurado",
                    action: { }
                )
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: AppColors.Card.shadow, radius: 8, y: 2)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
