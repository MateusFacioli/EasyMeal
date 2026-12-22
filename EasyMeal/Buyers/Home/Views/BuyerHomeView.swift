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
    @State private var selectedCategory: String?
    @State private var showFilters = false
    @State private var selectedSeller: Seller?
    @State private var showSellerAvailabilityAlert = false

    // Region for the map
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -23.5505, longitude: -46.6333),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    private var filteredSellers: [Seller] {
        BuyerHomeFilter.apply(
            to: viewModel.nearbySellers,
            searchText: searchText,
            selectedCategory: selectedCategory,
            buyerLocation: viewModel.buyerLocation,
            searchRadius: viewModel.searchRadius,
            showOnlyOpen: viewModel.showOnlyOpen
        )
    }

    private var mapAnnotations: [MapAnnotationItem] {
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
        if viewModel.buyerLocation != nil {
            annotations.append(buyerAnnotation)
        }
        
        return annotations
    }

    private var buyerAnnotation: MapAnnotationItem {
        MapAnnotationItem(
            id: "buyer_location",
            title: "Você",
            coordinate: viewModel.buyerLocation?.coordinate
                ?? CLLocationCoordinate2D(latitude: 0, longitude: 0),
            isBuyer: true,
            rating: 0,
            isOnline: false
        )
    }

    // MARK: - Body
    var body: some View {
        
        ZStack(alignment: .top) {
            BuyerHomeMapSection(
                region: $region,
                annotations: mapAnnotations,
                onSellerTap: selectSeller(withID:),
                onMapAppear: adjustMapToShowAllAnnotations
            )
            .ignoresSafeArea(edges: .horizontal)

            GeometryReader { _ in
                VStack(spacing: 0) {
                    headerView

                    Spacer()

                    if !filteredSellers.isEmpty && !viewModel.isLoading {
                        BuyerHomeSellersList(
                            sellers: filteredSellers,
                            isLoading: viewModel.isLoading,
                            favoriteSellerIds: viewModel.favoriteSellerIds,
                            onSellerTap: selectSeller(_:),
                            onToggleFavorite: viewModel.toggleFavorite(sellerId:)
                        )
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
        .sheet(item: $selectedSeller) { seller in
            SellerDetailView(
                seller: seller,
                buyerCoordinate: viewModel.buyerLocation?.coordinate
            )
        }
        .onReceive(NotificationCenter.default.publisher(for: .sellerAvailabilityRestored)) { _ in
            showSellerAvailabilityAlert = true
        }
        .alert("Comerciante disponível novamente", isPresented: $showSellerAvailabilityAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Um comerciante que você estava interagindo voltou a ficar disponível.")
        }
        .onAppear {
            viewModel.loadNearbySellers()
            if let buyerLocation = viewModel.buyerLocation {
                updateRegion(to: buyerLocation.coordinate)
            }
        }
        .onChange(of: viewModel.buyerLocation) { _, newLocation in
            guard let newLocation else { return }

            updateRegion(to: newLocation.coordinate)
            adjustMapToShowAllAnnotations()
        }
        .onChange(of: viewModel.nearbySellers.count) { _, _ in
            guard let buyerLocation = viewModel.buyerLocation else { return }

            updateRegion(to: buyerLocation.coordinate)
            adjustMapToShowAllAnnotations()
        }
    }

    private var headerView: some View {
        VStack(spacing: 0) {
            NavigationBarView(
                onLocationTap: { viewModel.refreshLocation() },
                onFilterTap: { showFilters = true }
            )
            .padding(.top, 8)
            .padding(.horizontal)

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
            AppColors.Background.secondary
                .opacity(0.95)
        )
    }

    private func selectSeller(_ seller: Seller) {
        selectedSeller = seller
    }

    private func selectSeller(withID sellerID: String) {
        guard let seller = filteredSellers.first(where: { $0.id == sellerID }) else {
            return
        }

        selectSeller(seller)
    }

    private func updateRegion(to location: CLLocationCoordinate2D) {
        region = MKCoordinateRegion(
            center: location,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }
    
    private func adjustMapToShowAllAnnotations() {
        guard let buyerLocation = viewModel.buyerLocation,
              let newRegion = BuyerHomeMapRegion.region(
                for: buyerLocation,
                sellers: filteredSellers
              ) else {
            return
        }

        withAnimation {
            region = newRegion
        }
    }
}

// MARK: - Preview
#Preview {
    BuyerHomeView()
}
