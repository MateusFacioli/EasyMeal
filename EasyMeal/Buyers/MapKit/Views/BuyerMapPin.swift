//
//  BuyerMapPin.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//
import SwiftUI

struct BuyerMapPin: View {
    var body: some View {
        Text("Você")
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(AppColors.Accent.white)
            .cornerRadius(10)
            .shadow(radius: 1)
            .offset(y: -24)
    }
}
