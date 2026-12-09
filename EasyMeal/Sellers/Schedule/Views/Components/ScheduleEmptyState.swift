//
//  ScheduleEmptyState.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct ScheduleEmptyState: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: AppIcons.Business.calendarPlus)
                .font(.system(size: 60))
                .foregroundColor(AppColors.Background.gradientGray)

            Text("Nenhum horário cadastrado")
                .font(.title3)
                .fontWeight(.medium)

            Text("Adicione seus horários de atendimento\npara que os clientes saibam onde encontrar você")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button(action: onAdd) {
                HStack {
                    Image(systemName: AppIcons.Misc.add)
                    Text("Adicionar Horário")
                }
                .fontWeight(.medium)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(AppColors.Accent.primary)
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
            }

            Spacer()
        }
    }
}
