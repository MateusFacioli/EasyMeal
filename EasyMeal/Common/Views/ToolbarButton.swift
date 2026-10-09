//
//  ToolbarButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI


struct ToolbarButton: View {
    let action: ToolbarAction
    
    var body: some View {
        Button(action: action.action) {
            VStack(spacing: 2) {
                Image(systemName: action.icon)
                    .font(.system(size: 18))
                Text(action.title)
                    .font(.system(size: 9))
                    .fontWeight(.medium)
            }
            .foregroundColor(AppColors.Accent.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(AppColors.Accent.noColor)
            .cornerRadius(10)
        }
    }
}
