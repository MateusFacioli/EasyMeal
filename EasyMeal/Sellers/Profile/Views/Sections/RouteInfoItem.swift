//
//  RouteInfoItem.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//
import SwiftUI
import MapKit
import Combine

struct RouteInfoItem: View {
    let icon: String; let value: String; let label: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(color).font(.subheadline)
            Text(value).font(.caption).fontWeight(.semibold)
            Text(label).font(.caption2).foregroundColor(AppColors.Accent.disabled)
        }
        .frame(maxWidth: .infinity)
    }
}
