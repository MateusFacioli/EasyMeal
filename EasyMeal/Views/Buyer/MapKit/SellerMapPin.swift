//
//  SellerMapPin.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//
import SwiftUI

struct SellerMapPin: View {
    let annotation: MapAnnotationItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                ZStack {
                    Circle()
                        .fill(AppColors.Accent.white)
                        .frame(width: 40, height: 40)
                        .shadow(radius: 2)

                    Image(
                        systemName: annotation.isOnline
                        ? AppIcons.Food.forkKnifeFill : AppIcons.Food.forkKnifeCircle
                    )
                    .font(.title2)
                    .foregroundColor(annotation.isOnline ? AppColors.Accent.tertiary : AppColors.Accent.disabled)
                }

                Text(annotation.title ?? "Comércio")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppColors.Accent.white)
                    .cornerRadius(10)
                    .shadow(radius: 1)

                if annotation.rating > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: AppIcons.Food.star)
                            .font(.system(size: 8))
                            .foregroundColor(AppColors.Accent.warning)
                        Text(String(format: "%.1f", annotation.rating))
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppColors.Accent.white)
                    .cornerRadius(10)
                    .shadow(radius: 1)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
