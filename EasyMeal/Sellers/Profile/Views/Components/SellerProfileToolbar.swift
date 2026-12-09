//
//  SellerProfileToolbar.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerProfileToolbar: ToolbarContent {
    let onEdit: () -> Void
    let onRefresh: () -> Void
    let onLogout: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button(action: onEdit) {
                    Label("Editar Perfil", systemImage: AppIcons.Navigation.editIcon)
                }

                Divider()

                Button(action: onRefresh) {
                    Label("Atualizar", systemImage: AppIcons.Navigation.refresh)
                }

                Divider()

                Button(role: .destructive, action: onLogout) {
                    Label("Sair", systemImage: AppIcons.Navigation.logout)
                }
            } label: {
                Image(systemName: AppIcons.Navigation.menu)
                    .font(.title3)
                    .foregroundColor(AppColors.Text.primary)
            }
        }
    }
}
