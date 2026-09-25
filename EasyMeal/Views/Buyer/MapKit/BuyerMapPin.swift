//
//  BuyerMapPin.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//
import SwiftUI

struct BuyerMapPin: View {
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: AppIcons.Location.navigate)
                .font(.title2)
                .foregroundColor(AppColors.Accent.primary)
                .background(
                    Circle()
                        .fill(AppColors.Accent.white)
                        .frame(width: 32, height: 32)
                )
            Text("Você")
                .font(.caption2)
                .fontWeight(.semibold)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(AppColors.Accent.white)
                .cornerRadius(10)
                .shadow(radius: 1)
        }
    }
}
