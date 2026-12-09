//
//  SignupHeaderView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SignupHeaderView: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: AppIcons.Navigation.back)
                    .font(.title2)
                    .foregroundColor(AppColors.Text.primary)
            }

            Spacer()

            Text(title)
                .font(.headline)

            Spacer()
        }
        .padding()
    }
}
