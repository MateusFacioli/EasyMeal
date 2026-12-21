//
//  PageToolbarView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct PageToolbarView: View {
    let title: String
    var subtitle: String? = nil
    var icon: String? = nil
    var showShadow: Bool = true
    var leadingAction: ToolbarAction? = nil
    var trailingAction: ToolbarAction? = nil
    var userType: UserType = .buyer
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                // Ação à esquerda (opcional)
                if let leading = leadingAction {
                    ToolbarButton(action: leading)
                }
                
                // Ícone (opcional)
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(AppColors.Accent.white)
                }
                
                // Título e subtítulo
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.Accent.white)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.white)
                    }
                }
                
                Spacer()
                
                // Ação à direita (opcional)
                if let trailing = trailingAction {
                    ToolbarButton(action: trailing)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(userType == .buyer ? AppColors.Gradients.splash : AppColors.Gradients.header)
        .cornerRadius(10, corners: .allCorners)
        .shadow(color: showShadow ? AppColors.Accent.disabled : AppColors.Accent.noColor,
                radius: showShadow ? 5 : 0,
                y: showShadow ? 2 : 0)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        // Com ações
        PageToolbarView(
            title: "Descobrir",
            subtitle: "Encontre comércios perto de você",
            icon: AppIcons.TabBar.discover,
            leadingAction: ToolbarAction(
                icon: AppIcons.Location.currentLocation,
                title: "Localização",
                action: { print("Localização tapped") }
            ), trailingAction: ToolbarAction(
                icon: AppIcons.Misc.filter,
                title: "Filtros",
                action: { print("Filtros tapped") }
            ), userType: .buyer
        )
        
        // Apenas título
        PageToolbarView(title: "Favoritos", icon: AppIcons.TabBar.favorites)
        
        // Com ação à direita
        PageToolbarView(
            title: "Tela inicial",
            subtitle: "Gerencie seu negócio",
            icon: AppIcons.TabBar.dashboard,
            trailingAction: ToolbarAction(
                icon: AppIcons.Misc.add,
                title: "Novo",
                action: { print("Novo tapped") }
            ), userType: .seller
        )
        
        // Sem sombra
        PageToolbarView(title: "Perfil", showShadow: false)
    }
}
