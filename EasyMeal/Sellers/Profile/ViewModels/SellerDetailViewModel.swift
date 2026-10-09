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
        guard let time = travelTime,
              let minutesStr = time.components(separatedBy: " ").first,
              let minutes = Int(minutesStr) else { return "--" }
        let wm = Int(Double(minutes) * 1.5)
        return wm < 60 ? "\(wm) min" : "\(wm/60)h \(wm%60)min"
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
        showRoute ? clearRoute() : calculateRoute()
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
    
    // MARK: - Private Methods
    private func setupMap() {
        if let loc = currentSeller.currentLocation {
            region = MKCoordinateRegion(
                center: loc.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
    }
    
    private func loadUpdatedSellerData() {
        isLoadingSeller = true
        
        let sellerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(seller.id)/sellerProfile"
        let userPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(seller.id)"
        
        databaseService.fetch(path: sellerProfilePath)
            .flatMap { [weak self] (profile: Seller) -> AnyPublisher<Seller, Error> in
                guard let self = self else { return Empty().eraseToAnyPublisher() }
                var updated = profile
                
                return Future<Seller, Error> { promise in
                    let ref = Database.database().reference().child(userPath).child("currentLocation")
                    ref.observeSingleEvent(of: .value) { snapshot in
                        if snapshot.exists(),
                           let dict = snapshot.value as? [String: Any],
                           let lat = dict["latitude"] as? Double,
                           let lng = dict["longitude"] as? Double {
                            updated.currentLocation = Location(
                                latitude: lat, longitude: lng,
                                address: dict["address"] as? String,
                                placeName: dict["placeName"] as? String
                            )
                        }
                        promise(.success(updated))
                    } withCancel: { _ in
                        promise(.success(updated))
                    }
                }.eraseToAnyPublisher()
            }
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
    
    private func calculateRoute() {
        guard let sellerCoord = currentSeller.currentLocation?.coordinate,
              let buyerCoord = currentBuyerCoordinate else { return }
        
        isLoadingRoute = true
        
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: buyerCoord))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: sellerCoord))
        req.transportType = .automobile
        
        MKDirections(request: req).calculate { [weak self] resp, error in
            DispatchQueue.main.async {
                self?.isLoadingRoute = false
                guard let self = self, let route = resp?.routes.first, error == nil else { return }
                
                self.route = route
                self.showRoute = true
                
                let min = Int(route.expectedTravelTime / 60)
                self.travelTime = min < 60 ? "\(min) min" : "\(min/60)h \(min%60)min"
                
                let km = route.distance / 1000
                self.travelDistance = km < 1 ? "\(Int(route.distance)) m" : String(format: "%.1f km", km)
            }
        }
    }
    
    private func recalculateRoute() {
        guard let sellerCoord = currentSeller.currentLocation?.coordinate,
              let buyerCoord = currentBuyerCoordinate else { return }
        
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: buyerCoord))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: sellerCoord))
        req.transportType = .automobile
        
        MKDirections(request: req).calculate { [weak self] resp, _ in
            DispatchQueue.main.async {
                guard let self = self, let newRoute = resp?.routes.first else { return }
                self.route = newRoute
                
                let min = Int(newRoute.expectedTravelTime / 60)
                self.travelTime = min < 60 ? "\(min) min" : "\(min/60)h \(min%60)min"
                
                let km = newRoute.distance / 1000
                self.travelDistance = km < 1 ? "\(Int(newRoute.distance)) m" : String(format: "%.1f km", km)
            }
        }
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
