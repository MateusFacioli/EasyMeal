//
//  LoginHeaderView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct LoginHeaderView: View {
    let onBack: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: AppIcons.Navigation.back)
                    .font(.title2)
                    .foregroundColor(AppColors.Text.primary)
            }

            Spacer()

            Text("Login")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()
        }
        .padding()
    }
}
