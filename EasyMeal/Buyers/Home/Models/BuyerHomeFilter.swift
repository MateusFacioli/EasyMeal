//
//  BuyerHomeFilter.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//
import CoreLocation

struct BuyerHomeFilter {
    static func apply(
        to sellers: [Seller],
        searchText: String,
        selectedCategory: String?,
        buyerLocation: CLLocation?,
        searchRadius: Double,
        showOnlyOpen: Bool
    ) -> [Seller] {
        var filteredSellers = sellers
            .filter { $0.currentLocation != nil }
        
        if showOnlyOpen {
            filteredSellers = filteredSellers.filter { $0.isOnline && $0.isAvailableNow }
        }

        if let buyerLocation {
            filteredSellers = filteredSellers.filter { seller in
                guard let sellerLocation = seller.currentLocation else { return false }

                let location = CLLocation(
                    latitude: sellerLocation.latitude,
                    longitude: sellerLocation.longitude
                )

                return location.distance(from: buyerLocation) <= searchRadius
            }
        }

        if let selectedCategory, selectedCategory != "Todos" {
            filteredSellers = filteredSellers.filter {
                $0.safeDescription.localizedCaseInsensitiveContains(selectedCategory)
            }
        }

        guard !searchText.isEmpty else { return filteredSellers }

        return filteredSellers.filter {
            $0.businessName.localizedCaseInsensitiveContains(searchText)
                || $0.safeDescription.localizedCaseInsensitiveContains(searchText)
        }
    }
}
