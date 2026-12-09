//
//  BuyerHomeMapSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import CoreLocation
import MapKit
import SwiftUI

struct BuyerHomeMapSection: View {
    @Binding var region: MKCoordinateRegion

    let buyerLocation: CLLocation?
    let annotations: [MapAnnotationItem]
    let onSellerTap: (String) -> Void
    let onMapAppear: () -> Void

    var body: some View {
        Group {
            if buyerLocation != nil {
                BuyerMapView(
                    region: $region,
                    annotations: annotations,
                    onSellerTap: onSellerTap
                )
                .onAppear(perform: onMapAppear)
            } else {
                AppColors.SystemGray.gray6
                    .overlay {
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Carregando mapa...")
                                .font(.caption)
                                .foregroundColor(AppColors.Accent.disabled)
                        }
                    }
            }
        }
    }
}
