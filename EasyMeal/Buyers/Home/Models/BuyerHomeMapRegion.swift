//
//  BuyerHomeMapRegion.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import MapKit

struct BuyerHomeMapRegion {
    static func region(
        for buyerLocation: CLLocation,
        sellers: [Seller]
    ) -> MKCoordinateRegion? {
        let coordinates = [buyerLocation.coordinate] + sellers.compactMap { seller in
            guard let location = seller.currentLocation else { return nil }

            return CLLocationCoordinate2D(
                latitude: location.latitude,
                longitude: location.longitude
            )
        }

        guard !coordinates.isEmpty else { return nil }

        if coordinates.count == 1 {
            return MKCoordinateRegion(
                center: buyerLocation.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }

        let latitudes = coordinates.map(\.latitude)
        let longitudes = coordinates.map(\.longitude)
        let minLatitude = latitudes.min() ?? buyerLocation.coordinate.latitude
        let maxLatitude = latitudes.max() ?? buyerLocation.coordinate.latitude
        let minLongitude = longitudes.min() ?? buyerLocation.coordinate.longitude
        let maxLongitude = longitudes.max() ?? buyerLocation.coordinate.longitude

        let latitudePadding = (maxLatitude - minLatitude) * 0.2
        let longitudePadding = (maxLongitude - minLongitude) * 0.2

        let center = CLLocationCoordinate2D(
            latitude: (minLatitude + maxLatitude) / 2,
            longitude: (minLongitude + maxLongitude) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max(0.01, (maxLatitude - minLatitude) + latitudePadding * 2),
            longitudeDelta: max(0.01, (maxLongitude - minLongitude) + longitudePadding * 2)
        )

        return MKCoordinateRegion(center: center, span: span)
    }
}
