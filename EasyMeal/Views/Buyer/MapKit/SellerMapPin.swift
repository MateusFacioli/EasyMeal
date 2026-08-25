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
                        .fill(Color.white)
                        .frame(width: 40, height: 40)
                        .shadow(radius: 2)

                    Image(
                        systemName: annotation.isOnline
                            ? "fork.knife.circle.fill" : "fork.knife.circle"
                    )
                    .font(.title2)
                    .foregroundColor(annotation.isOnline ? .orange : .gray)
                }

                Text(annotation.title ?? "Comércio")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(radius: 1)

                if annotation.rating > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", annotation.rating))
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(radius: 1)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
