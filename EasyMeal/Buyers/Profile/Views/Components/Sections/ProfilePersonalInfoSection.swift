//
//  ProfilePersonalInfoSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfilePersonalInfoSection: View {
    let user: UserModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Informações Pessoais", icon: AppIcons.Document.cpf)
            
            VStack(spacing: 0) {
                InfoRow(
                    icon: AppIcons.Document.document,
                    title: "CPF",
                    value: Validators.obfuscateCPF(user.cpf_cnpj),
                    color: .appAccent
                )
                
                Divider()
                    .padding(.leading, 56)
                
                InfoRow(
                    icon: AppIcons.Communication.phone,
                    title: "Telefone",
                    value: Validators.formatCellphone(user.phone),
                    color: .appSuccess
                )
                
                if let address = user.address, !address.isEmpty {
                    Divider()
                        .padding(.leading, 56)
                    
                    InfoRow(
                        icon: AppIcons.TabBar.dashboard,
                        title: "Endereço",
                        value: address,
                        color: .appWarning
                    )
                }
                
                Divider()
                    .padding(.leading, 56)
                
                InfoRow(
                    icon: AppIcons.Document.calendar,
                    title: "Membro desde",
                    value: user.createdAt.formatted(date: .abbreviated, time: .omitted),
                    color: AppColors.Accent.prepared
                )
            }
            .background(Color.appCardBackground)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}

// MARK: - Preview
struct ProfilePersonalInfoSection_Previews: PreviewProvider {
    static var previews: some View {
        ProfilePersonalInfoSection(
            user: UserModel(
                id: "1",
                email: "cliente@email.com",
                name: "Maria Silva",
                cpf_cnpj: "12345678900",
                phone: "11999998888",
                address: "Rua das Flores, 123",
                userType: .buyer
            )
        )
        .padding()
        .background(Color.appBackground)
    }
}
