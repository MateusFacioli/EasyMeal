//
//  BuyerHomeView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import MapKit
import SwiftUI

struct BuyerHomeView: View {
    @StateObject private var viewModel = BuyerHomeViewModel()
    @State private var searchText = ""
    @State private var selectedCategory: String? = nil
    @State private var showFilters = false
    @State private var selectedSeller: Seller? = nil
    @State private var showSellerDetail = false

    // Region for the map
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    // MARK: - Computed Properties
    var mapAnnotations: [MapAnnotationItem] {
        var annotations = filteredSellers.compactMap { seller -> MapAnnotationItem? in
            guard let location = seller.currentLocation else { return nil }
            
            return MapAnnotationItem(
                id: seller.id,
                title: seller.businessName,
                coordinate: CLLocationCoordinate2D(
                    latitude: location.latitude,
                    longitude: location.longitude
                ),
                isBuyer: false,
                rating: seller.safeRating,
                isOnline: seller.isOnline
            )
        }
        
        if let buyerLocation = viewModel.buyerLocation {
            annotations.append(buyerAnnotation)
        }
        
        return annotations
    }

    var filteredSellers: [Seller] {
        var sellers = viewModel.nearbySellers

        // Filter only online sellers
        sellers = sellers.filter { $0.isOnline }
        sellers = sellers.filter { $0.currentLocation != nil }

        // Filtrar por distância
        if let buyerLocation = viewModel.buyerLocation {
            sellers = sellers.filter {
                if let sellerLoc = $0.currentLocation {
                    let sellerLocation = CLLocation(
                        latitude: sellerLoc.latitude,
                        longitude: sellerLoc.longitude
                    )
                    let distance = sellerLocation.distance(from: buyerLocation)
                    return distance <= viewModel.searchRadius
                }
                return false
            }
        }

        // Filtrar por categoria
        if let category = selectedCategory, category != "Todos" {
            sellers = sellers.filter {
                $0.safeDescription.localizedCaseInsensitiveContains(category)
            }
        }

        // Filtrar por texto de busca
        if !searchText.isEmpty {
            sellers = sellers.filter {
                $0.businessName.localizedCaseInsensitiveContains(searchText)
                    || $0.safeDescription.localizedCaseInsensitiveContains(searchText)
            }
        }

        return sellers
    }

    private var buyerAnnotation: MapAnnotationItem {
        if let loc = viewModel.buyerLocation {
            return MapAnnotationItem(
                id: "buyer_location",
                title: "Você",
                coordinate: loc.coordinate,
                isBuyer: true,
                rating: 0,
                isOnline: false
            )
        }
        return MapAnnotationItem(
            id: "buyer_location",
            title: "Você",
            coordinate: CLLocationCoordinate2D(latitude: 0, longitude: 0),
            isBuyer: true,
            rating: 0,
            isOnline: false
        )
    }

    // MARK: - Body
    var body: some View {
        
        ZStack(alignment: .top) {
            mapView
                .ignoresSafeArea(edges: .horizontal)
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: geometry.safeAreaInsets.top)
                        NavigationBarView(
                                                   onLocationTap: { viewModel.refreshLocation() },
                                                   onFilterTap: { showFilters = true }
                                               )
                                               .padding(.top, 8)
                                               
                                               SearchBar(searchText: $searchText)
                                                   .padding(.horizontal)
                                                   .padding(.top, 8)

                                               CategoryScrollView(
                                                   categories: viewModel.categories,
                                                   selectedCategory: $selectedCategory
                                               )
                                               .padding(.top, 12)
                                               .padding(.bottom, 8)
                                           }
                                           .background(
                                               Color(.systemBackground)
                                                   .opacity(0.95)
                                                   .shadow(
                                                       color: .black.opacity(0.05),
                                                       radius: 5,
                                                       y: 2
                                                   )
                                           )

                                           Spacer()

                                           if !filteredSellers.isEmpty && !viewModel.isLoading {
                                               sellersList
                                                   .padding(.bottom, 80)
                                                   .frame(
                                                    maxWidth: 350,
                                                    maxHeight: 250,
                                                    alignment: .bottom
                                                   )
                                           }
                                       }
                                       .frame(
                                           maxWidth: .infinity,
                                           maxHeight: .infinity,
                                           alignment: .top
                                       )
                                   }
                               }
                               .navigationBarHidden(true)
                               .sheet(isPresented: $showFilters) {
            FilterView(
                radius: $viewModel.searchRadius,
                showOnlyOpen: $viewModel.showOnlyOpen,
                sortBy: $viewModel.sortBy
            )
        }
        .sheet(isPresented: $showSellerDetail) {
            if let seller = selectedSeller {
                SellerDetailView(seller: seller, buyerCoordinate: viewModel.buyerLocation?.coordinate)
            }
        }
        .onAppear {
            viewModel.loadNearbySellers()
            if let buyerLoc = viewModel.buyerLocation {
                updateRegion(to: buyerLoc.coordinate)
            }
        }
        .onChange(of: viewModel.buyerLocation) { newLocation in
            if let loc = newLocation {
                updateRegion(to: loc.coordinate)
                adjustMapToShowAllAnnotations()
            }
        }
        .onChange(of: viewModel.nearbySellers.count) { _ in
            if let loc = viewModel.buyerLocation {
                updateRegion(to: loc.coordinate)
                adjustMapToShowAllAnnotations()
            }
        }
    }

    // MARK: - Map View Component
        @ViewBuilder
        private var mapView: some View {
            if let buyerLocation = viewModel.buyerLocation {
                BuyerMapView(
                    region: $region,
                    annotations: mapAnnotations,
                    onSellerTap: { sellerId in
                        if let seller = filteredSellers.first(where: { $0.id == sellerId }) {
                            selectedSeller = seller
                            showSellerDetail = true
                        }
                    }
                )
                .onAppear {
                    adjustMapToShowAllAnnotations()
                }
            } else {
                Color(.systemGray6)
                    .overlay(
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Carregando mapa...")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    )
            }
        }

    // MARK: - Sellers List Component
    @ViewBuilder
    private var sellersList: some View {
        if !filteredSellers.isEmpty && !viewModel.isLoading {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filteredSellers) { seller in
                        SellerCard(seller: seller)
                            .onTapGesture {
                                selectedSeller = seller
                                showSellerDetail = true
                            }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 300)
            .background(
                Color(.systemBackground)
                    .opacity(0.95)
                    .cornerRadius(20, corners: [.topLeft, .topRight])
                    .shadow(color: .black.opacity(0.1), radius: 8, y: -2)
            )
        } else if viewModel.isLoading {
            // Loading state
            HStack {
                Spacer()
                ProgressView("Buscando comerciantes...")
                Spacer()
            }
            .padding()
            .background(
                Color(.systemBackground)
                    .opacity(0.95)
                    .cornerRadius(20, corners: [.topLeft, .topRight])
            )
            .padding(.bottom, 80)
        } else {
            // Nenhum seller online
            HStack {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "storefront.fill")
                        .font(.title)
                        .foregroundColor(.gray)
                    Text("Nenhum comércio online por perto")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("Aumente o raio de busca ou volte mais tarde")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .padding()
                Spacer()
            }
            .background(
                Color(.systemBackground)
                    .opacity(0.95)
                    .cornerRadius(20, corners: [.topLeft, .topRight])
            )
            .padding(.bottom, 80)
        }
    }

    // MARK: - Helper Methods
    private func updateRegion(to location: CLLocationCoordinate2D) {
        region = MKCoordinateRegion(
            center: location,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }
    
    private func adjustMapToShowAllAnnotations() {
        guard let buyerLocation = viewModel.buyerLocation else { return }
        
        var allCoordinates: [CLLocationCoordinate2D] = [buyerLocation.coordinate]
        
        let sellerCoordinates = filteredSellers.compactMap { seller -> CLLocationCoordinate2D? in
            guard let location = seller.currentLocation else { return nil }
            return CLLocationCoordinate2D(
                latitude: location.latitude,
                longitude: location.longitude
            )
        }
        
        allCoordinates.append(contentsOf: sellerCoordinates)
        
        guard !allCoordinates.isEmpty else { return }
        
        if allCoordinates.count == 1 {
            updateRegion(to: buyerLocation.coordinate)
            return
        }
        
        var minLat = allCoordinates[0].latitude
        var maxLat = allCoordinates[0].latitude
        var minLon = allCoordinates[0].longitude
        var maxLon = allCoordinates[0].longitude
        
        for coord in allCoordinates {
            minLat = min(minLat, coord.latitude)
            maxLat = max(maxLat, coord.latitude)
            minLon = min(minLon, coord.longitude)
            maxLon = max(maxLon, coord.longitude)
        }
        
        let latPadding = (maxLat - minLat) * 0.2
        let lonPadding = (maxLon - minLon) * 0.2
        
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        
        let span = MKCoordinateSpan(
            latitudeDelta: max(0.01, (maxLat - minLat) + latPadding * 2),
            longitudeDelta: max(0.01, (maxLon - minLon) + lonPadding * 2)
        )
        
        withAnimation {
            region = MKCoordinateRegion(center: center, span: span)
        }
    }
}

// MARK: - Preview
#Preview {
    BuyerHomeView()
}
