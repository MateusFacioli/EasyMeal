//
//  MainHomeLoginPrompt.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct MainHomeLoginPrompt: View {
    let onLoginSelected: () -> Void

    var body: some View {
        Button(action: onLoginSelected) {
            HStack {
                Text("Já tem uma conta?")
                    .foregroundColor(AppColors.Accent.disabled)

                Text("Entre aqui")
                    .foregroundColor(AppColors.Accent.primary)
                    .fontWeight(.semibold)
            }
            .font(.subheadline)
        }
        .padding(.bottom, 30)
    }
}
