//
//  LocationInfoRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI

struct LocationInfoRow: View {
    let location: Location?
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Image(systemName: AppIcons.Location.pin)
                    .foregroundColor(AppColors.Accent.primary).font(.title3).frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Localização").font(.headline)
                    if let location = location {
                        Text(location.address ?? "Localização salva")
                            .font(.subheadline).foregroundColor(AppColors.Text.primary)
                        if let placeName = location.placeName, !placeName.isEmpty {
                            Text(placeName).font(.caption).foregroundColor(AppColors.Accent.disabled)
                        }
                        Text("Lat: \(String(format: "%.4f", location.latitude))")
                            .font(.caption2).foregroundColor(AppColors.Accent.disabled)
                        Text("Lng: \(String(format: "%.4f", location.longitude))")
                            .font(.caption2).foregroundColor(AppColors.Accent.disabled)
                    } else {
                        Text("Localização não definida")
                            .font(.subheadline).foregroundColor(AppColors.Accent.tertiary)
                    }
                }
                Spacer()
            }
            
            Button(action: action) {
                Text("Alterar Localização")
                    .font(.caption).foregroundColor(AppColors.Accent.primary).underline()
            }
            .padding(.leading, 35)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
