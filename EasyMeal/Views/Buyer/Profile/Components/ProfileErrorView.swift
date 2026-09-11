//
//  ProfileErrorView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfileErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: AppIcons.Misc.personCrop)
                .font(.system(size: 60))
                .foregroundColor(.appTextSecondary.opacity(0.5))
            
            Text("Não foi possível carregar")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.appTextSecondary)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: onRetry) {
                HStack {
                    Image(systemName: AppIcons.Navigation.refresh)
                    Text("Tentar novamente")
                }
                .font(.subheadline)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.appAccent)
                .foregroundColor(AppColors.Accent.white)
                .cornerRadius(10)
            }
        }
        .padding(.top, 80)
    }
}
