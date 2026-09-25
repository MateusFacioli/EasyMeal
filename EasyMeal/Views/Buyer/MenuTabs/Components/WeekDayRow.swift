//
//  WeekDayRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Foundation
import SwiftUI

struct WeekDayRow: View {
    let dayName: String
    let hours: String
    let location: String?
    let isActive: Bool
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                HStack {
                    if isToday {
                        Circle()
                            .fill(AppColors.Accent.primary)
                            .frame(width: 6, height: 6)
                    }
                    
                    Text(dayName)
                        .font(.subheadline)
                        .fontWeight(isToday ? .bold : .regular)
                }
                .frame(width: 100, alignment: .leading)
                
                Text(hours)
                    .font(.subheadline)
                    .foregroundColor(isActive ? AppColors.Text.primary : AppColors.Accent.disabled)
                
                Spacer()
                
                if !isActive {
                    Text("Fechado")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(AppColors.Background.gradientGray)
                        .foregroundColor(AppColors.Accent.disabled)
                        .cornerRadius(10)
                }
            }
            
            if let address = location, isActive {
                HStack {
                    Spacer()
                    Text(address)
                        .font(.caption2)
                        .foregroundColor(AppColors.Accent.disabled)
                        .padding(.leading, 100)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(isToday ? AppColors.Background.gradientBlue : AppColors.Accent.noColor)
        .cornerRadius(10)
    }
}
