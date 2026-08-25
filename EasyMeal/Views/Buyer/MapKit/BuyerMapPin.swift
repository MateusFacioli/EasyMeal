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
            Image(systemName: "location.circle.fill")
                .font(.title2)
                .foregroundColor(.blue)
                .background(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 32, height: 32)
                )
            Text("Você")
                .font(.caption2)
                .fontWeight(.semibold)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(radius: 1)
        }
    }
}
