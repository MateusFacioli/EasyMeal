//
//  SellerAccountActionsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/07/26.
//

import SwiftUI

struct SellerAccountActionsSection: View {
    let onLogout: () -> Void
    let onDeleteAccount: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Botão Sair
            Button(action: onLogout) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Sair da Conta")
                }
                .font(.subheadline).fontWeight(.medium)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.red.opacity(0.08))
                .cornerRadius(12)
            }
            
            // ✅ Botão Excluir Conta
            Button(action: onDeleteAccount) {
                HStack {
                    Image(systemName: "trash")
                    Text("Excluir Conta")
                }
                .font(.subheadline).fontWeight(.medium)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.red.opacity(0.05))
                .cornerRadius(12)
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
        .padding(.bottom, 30)
    }
}
