//
//  SellerDetailViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//

import SwiftUI
import MapKit
import Combine
import FirebaseDatabase

class SellerDetailViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var updatedSeller: Seller?
    @Published var isLoadingSeller = true
    @Published var showRoute = false
    @Published var travelTime: String?
    @Published var travelDistance: String?
    @Published var isLoadingRoute = false
    @Published var route: MKRoute?
    @Published var selectedTransportMode: RouteTransportMode = .walking
    @Published var showSteps = false
    @Published var liveBuyerCoordinate: CLLocationCoordinate2D?
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -23.5505, longitude: -46.6333),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    
    // MARK: - Private Properties
    private let seller: Seller
    private let buyerCoordinate: CLLocationCoordinate2D?
    private var cancellables = Set<AnyCancellable>()
    private var locationTimer: Timer?
    private let databaseService: DatabaseServiceProtocol
    private let sellerRepository: SellerRepositoryProtocol
    
    // MARK: - Computed Properties
    var currentSeller: Seller {
        updatedSeller ?? seller
    }
    
    var currentBuyerCoordinate: CLLocationCoordinate2D? {
        liveBuyerCoordinate ?? buyerCoordinate
    }
    
    var annotations: [MapAnnotationItem] {
        var items: [MapAnnotationItem] = []
        
        if let loc = currentSeller.currentLocation {
            items.append(MapAnnotationItem(
                id: currentSeller.id,
                title: currentSeller.businessName,
                coordinate: loc.coordinate
            ))
        }
        
        if let buyer = currentBuyerCoordinate {
            items.append(MapAnnotationItem(
                id: "buyer",
                title: "Você",
                coordinate: buyer,
                isBuyer: true
            ))
        }
        
        return items
    }
    
    var walkingTime: String {
        guard selectedTransportMode == .walking else { return "--" }
        return travelTime ?? "--"
    }

    var isWalkingRoute: Bool {
        selectedTransportMode == .walking
    }
    
    var routeSteps: [(index: Int, step: MKRoute.Step, total: Int)] {
        guard let route = route else { return [] }
        return Array(route.steps.enumerated()).map { ($0.offset, $0.element, route.steps.count) }
    }
    
    // MARK: - Init
    init(seller: Seller, buyerCoordinate: CLLocationCoordinate2D?, databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.seller = seller
        self.buyerCoordinate = buyerCoordinate
        self.databaseService = databaseService
        self.sellerRepository = SellerRepository(databaseService: databaseService)
    }
    
    // MARK: - Public Methods
    func loadData() {
        loadUpdatedSellerData()
        setupMap()
        startLocationUpdates()
    }
    
    func cleanup() {
        stopLocationUpdates()
    }
    
    func toggleRoute() {
        if showRoute {
            clearRoute()
        } else {
            focusMap(for: selectedTransportMode)
            calculateRoute(for: selectedTransportMode)
        }
    }

    func selectTransportMode(_ mode: RouteTransportMode) {
        selectedTransportMode = mode
        showSteps = false
        focusMap(for: mode)
        calculateRoute(for: mode)
    }
    
    func directionIcon(for instruction: String) -> String {
        let lower = instruction.lowercased()
        if lower.contains("direita") { return "arrow.turn.up.right" }
        if lower.contains("esquerda") { return "arrow.turn.up.left" }
        if lower.contains("continue") || lower.contains("siga") { return "arrow.up" }
        if lower.contains("rotatória") { return "arrow.triangle.turn.up.right.circle" }
        if lower.contains("chegou") || lower.contains("destino") { return "flag.checkered" }
        return "arrow.up"
    }
    
    func formatDistance(_ d: Double) -> String {
        if d < 10 { return "\(Int(d)) m" }
        if d < 1000 { return "\(Int(d)) m" }
        return String(format: "%.1f km", d / 1000)
    }

    func walkingSafetyNotice(for step: MKRoute.Step) -> String? {
        guard isWalkingRoute else { return nil }

        let instruction = step.instructions.lowercased()
        let crossingTerms = ["através", "cross", "faixa", "semáforo", "semaforo", "intersection", "cruzamento"]
        guard crossingTerms.contains(where: instruction.contains) else { return nil }

        return "Atenção: atravesse na faixa, respeite o semáforo e olhe para os dois lados."
    }
    
    // MARK: - Private Methods
    private func setupMap() {
        if let loc = currentSeller.currentLocation {
            region = MKCoordinateRegion(
                center: loc.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
    }

    private func focusMap(for mode: RouteTransportMode, route: MKRoute? = nil) {
        if mode == .automobile, let route {
            var routeRect = route.polyline.boundingMapRect
            let horizontalPadding = max(routeRect.size.width * 0.22, 1_000)
            let verticalPadding = max(routeRect.size.height * 0.22, 1_000)

            routeRect = routeRect.insetBy(
                dx: -horizontalPadding,
                dy: -verticalPadding
            )

            var routeRegion = MKCoordinateRegion(routeRect)
            routeRegion.span.latitudeDelta *= 1.08
            routeRegion.span.longitudeDelta *= 1.08
            region = routeRegion
            return
        }

        guard let sellerCoordinate = currentSeller.currentLocation?.coordinate,
              let buyerCoordinate = currentBuyerCoordinate else {
            return
        }

        let center = CLLocationCoordinate2D(
            latitude: (buyerCoordinate.latitude + sellerCoordinate.latitude) / 2,
            longitude: (buyerCoordinate.longitude + sellerCoordinate.longitude) / 2
        )

        let latitudeDistance = abs(buyerCoordinate.latitude - sellerCoordinate.latitude)
        let longitudeDistance = abs(buyerCoordinate.longitude - sellerCoordinate.longitude)
        let padding = mode == .walking ? 1.35 : 1.85
        let minimumSpan = mode == .walking ? 0.004 : 0.006

        region = MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: max(latitudeDistance * padding, minimumSpan),
                longitudeDelta: max(longitudeDistance * padding, minimumSpan)
            )
        )
    }
    
    private func loadUpdatedSellerData() {
        isLoadingSeller = true
        
        sellerRepository.fetchSeller(userId: seller.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    self?.updatedSeller = self?.seller
                }
                self?.isLoadingSeller = false
            } receiveValue: { [weak self] updated in
                self?.updatedSeller = updated
                self?.isLoadingSeller = false
                self?.setupMap()
            }
            .store(in: &cancellables)
    }
    
    private func startLocationUpdates() {
        liveBuyerCoordinate = buyerCoordinate
        
        //atualizando localizacao a cada 5s
        locationTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            LocationService().getCurrentLocation()
                .receive(on: DispatchQueue.main)
                .sink { _ in } receiveValue: { [weak self] location in
                    self?.liveBuyerCoordinate = location.coordinate
                    if self?.showRoute == true {
                        self?.recalculateRoute()
                    }
                }
                .store(in: &self.cancellables)
        }
    }
    
    private func stopLocationUpdates() {
        locationTimer?.invalidate()
        locationTimer = nil
    }
    
    private func calculateRoute(for mode: RouteTransportMode) {
        guard let sellerCoord = currentSeller.currentLocation?.coordinate,
              let buyerCoord = currentBuyerCoordinate else { return }
        
        isLoadingRoute = true
        
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: buyerCoord))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: sellerCoord))
        req.transportType = mode == .walking ? .walking : .automobile
        req.requestsAlternateRoutes = false
        
        MKDirections(request: req).calculate { [weak self] resp, error in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoadingRoute = false

                guard error == nil, let calculatedRoute = resp?.routes.first else {
                    self.route = nil
                    self.showRoute = false
                    return
                }

                self.selectedTransportMode = mode
                self.route = calculatedRoute
                self.focusMap(for: mode, route: calculatedRoute)
                self.showRoute = true
                self.travelTime = self.formatTravelTime(calculatedRoute.expectedTravelTime)
                self.travelDistance = self.formatDistance(calculatedRoute.distance)
            }
        }
    }
    
    private func recalculateRoute() {
        calculateRoute(for: selectedTransportMode)
    }

    private func formatTravelTime(_ seconds: TimeInterval) -> String {
        let minutes = max(1, Int(ceil(seconds / 60)))
        return minutes < 60
            ? "\(minutes) min"
            : "\(minutes / 60)h \(minutes % 60)min"
    }
    
    private func clearRoute() {
        showRoute = false
        route = nil
        travelTime = nil
        travelDistance = nil
        showSteps = false
        setupMap()
    }
}
