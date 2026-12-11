//
//  BuyerMapView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/06/26.
//

import MapKit
import SwiftUI

// MARK: - Buyer Map View
struct BuyerMapView: View {
    @Binding var region: MKCoordinateRegion
    let annotations: [MapAnnotationItem]
    let onSellerTap: (String) -> Void

    var body: some View {
        Map(
            coordinateRegion: $region,
            interactionModes: .all,
            showsUserLocation: true,
            annotationItems: annotations
        ) { item in
            MapAnnotation(coordinate: item.coordinate) {
                if item.isBuyer {
                    BuyerMapPin()
                } else {
                    SellerMapPin(
                        annotation: item,
                        onTap: { onSellerTap(item.id) }
                    )
                }
            }
        }
    }
}
