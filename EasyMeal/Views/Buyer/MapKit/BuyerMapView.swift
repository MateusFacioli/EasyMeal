//
//  BuyerMapView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/06/26.
//

import MapKit
import SwiftUI

// MARK: - Map Annotation Model
struct SellerAnnotation: Identifiable, Equatable {
    let id: String
    let title: String?
    let coordinate: CLLocationCoordinate2D
    var isBuyer: Bool = false
    var rating: Double = 0
    var isOnline: Bool = false

    static func == (lhs: SellerAnnotation, rhs: SellerAnnotation) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Buyer Map View
struct BuyerMapView: View {
    @Binding var region: MKCoordinateRegion
    let annotations: [SellerAnnotation]
    let onSellerTap: (String) -> Void

    var body: some View {
        Map(coordinateRegion: $region, annotationItems: annotations) { item in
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

// MARK: - Buyer Map Pin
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

// MARK: - Seller Map Pin
struct SellerMapPin: View {
    let annotation: SellerAnnotation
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
