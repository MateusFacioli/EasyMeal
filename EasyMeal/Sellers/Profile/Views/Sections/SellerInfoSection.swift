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
            SectionHeader(title: "Informações do Negócio", icon: AppIcons.Document.cnpj)
            
            VStack(spacing: 0) {
                InfoCardRow(
                    icon: AppIcons.Misc.textAlign,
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
                    icon: AppIcons.Business.schedule,
                    title: "Horários",
                    value: (seller?.hasSchedules ?? false) ? "Horários configurados" : "Não configurados",
                    action: onScheduleSetup
                )
                
                Divider().padding(.leading, 56)
                
                InfoCardRow(
                    icon: AppIcons.Business.menu,
                    title: "Cardápio",
                    value: (seller?.hasMenu ?? false) ? "Cardápio ativo" : "Não configurado",
                    action: { }
                )
            }
            .background(AppColors.Background.primary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}
