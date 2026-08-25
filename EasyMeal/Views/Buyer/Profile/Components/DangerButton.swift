//
//  DangerButton.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//
import SwiftUI

struct DangerButton: View {
    let icon: String
    let title: String
    let style: DangerButtonStyle
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.appDanger)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.appDanger.opacity(style.opacity))
            .cornerRadius(12)
        }
    }
}
