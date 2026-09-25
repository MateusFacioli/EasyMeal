//
//  RatingDistributionRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct RatingDistributionRow: View {
    let starCount: Int
    let percentage: Double
    
    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                Text("\(starCount)")
                    .font(.caption)
                Image(systemName: AppIcons.Food.star)
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.tertiary)
            }
            .frame(width: 35, alignment: .leading)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(AppColors.Background.gradientGray)
                        .frame(width: geometry.size.width, height: 6)
                        .cornerRadius(10)
                    
                    Rectangle()
                        .fill(AppColors.Accent.tertiary)
                        .frame(width: geometry.size.width * (percentage / 100), height: 6)
                        .cornerRadius(10)
                }
            }
            .frame(height: 6)
            
            Text("\(Int(percentage))%")
                .font(.caption)
                .frame(width: 35, alignment: .trailing)
        }
    }
}
