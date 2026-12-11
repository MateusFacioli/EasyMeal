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

    let annotations: [MapAnnotationItem]
    let onSellerTap: (String) -> Void
    let onMapAppear: () -> Void

    var body: some View {
        BuyerMapView(
            region: $region,
            annotations: annotations,
            onSellerTap: onSellerTap
        )
        .onAppear(perform: onMapAppear)
    }
}
