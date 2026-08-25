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
                Image(systemName: "mappin.circle")
                    .foregroundColor(.blue).font(.title3).frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Localização").font(.headline)
                    if let location = location {
                        Text(location.address ?? "Localização salva")
                            .font(.subheadline).foregroundColor(.primary)
                        if let placeName = location.placeName, !placeName.isEmpty {
                            Text(placeName).font(.caption).foregroundColor(.gray)
                        }
                        Text("Lat: \(String(format: "%.4f", location.latitude))")
                            .font(.caption2).foregroundColor(.gray)
                        Text("Lng: \(String(format: "%.4f", location.longitude))")
                            .font(.caption2).foregroundColor(.gray)
                    } else {
                        Text("Localização não definida")
                            .font(.subheadline).foregroundColor(.orange)
                    }
                }
                Spacer()
            }
            
            Button(action: action) {
                Text("Alterar Localização")
                    .font(.caption).foregroundColor(.blue).underline()
            }
            .padding(.leading, 35)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
