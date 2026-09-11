//
//  TimelineStep.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct TimelineStep: View {
    let icon: String
    let label: String
    let isCompleted: Bool
    let isCurrent: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(isCompleted ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                .frame(width: 20, height: 20)
                .background(isCurrent ? AppColors.Background.gradientGreen : AppColors.Accent.noColor)
                .clipShape(Circle())
            
            Text(label)
                .font(.caption2)
                .foregroundColor(isCompleted ? AppColors.Accent.secondary : AppColors.Accent.disabled)
        }
        .frame(width: 60)
    }
}
