//
//  BuyerHomeViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import Foundation
import CoreLocation
import FirebaseDatabase

class BuyerHomeViewModel: ObservableObject {
    @Published var nearbySellers: [Seller] = []
    @Published var categories: [String] = ["Lanches 🍔", "Bebidas 🥤", "Doces 🍫", "Salgados 🥨", "Saudável 🏋️‍♂️", "Praia 🏖️"]
    @Published var isLoading = false
    @Published var searchRadius: Double = 1000 // 1km default
    @Published var showOnlyOpen = true
    @Published var sortBy: SortOption = .distance
    @Published var buyerLocation: CLLocation?
    @Published var errorMessage: String?

    private let databaseService: DatabaseServiceProtocol
    private let locationService: LocationServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService(),
         locationService: LocationServiceProtocol = LocationService()) {
        self.databaseService = databaseService
        self.locationService = locationService
    }
    
    func loadNearbySellers() {
        isLoading = true
        errorMessage = nil
        
        // Obter localização
        locationService.getCurrentLocation()
            .flatMap { [weak self] userLocation -> AnyPublisher<[String], Error> in
                guard let self = self else {
                    return Fail(error: NSError()).eraseToAnyPublisher()
                }
                
                self.buyerLocation = CLLocation(
                    latitude: userLocation.latitude,
                    longitude: userLocation.longitude
                )
                
                print("📍 Localização do comprador: \(userLocation.latitude), \(userLocation.longitude)")
                
                // Buscar lista de IDs de sellers (como UserModel para pegar os IDs)
                let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)"
                                
                return self.databaseService.fetchAll(path: path)
                    .map { (users: [UserModel]) -> [String] in
                            let ids = users.map { $0.id }
                            print("🔍 \(ids.count) sellers encontrados: \(ids)")
                                return ids
                            }
                                .eraseToAnyPublisher()
                        }
                    .flatMap { [weak self] sellerIds -> AnyPublisher<[Seller], Error> in
                        guard let self = self, !sellerIds.isEmpty else {
                            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
                        }
                                
                            // Buscar sellerProfile de cada um
                        let publishers: [AnyPublisher<Seller, Error>] = sellerIds.compactMap { sellerId in
                                let profilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(sellerId)/sellerProfile"
                                
                            return self.databaseService.fetch(path: profilePath)
                                    .flatMap { (seller: Seller) -> AnyPublisher<Seller, Error> in
                                    // Buscar localização
                                        return self.fetchLocationForSeller(seller)
                                    }
                                    .catch { error -> AnyPublisher<Seller, Error> in
                                        print("⚠️ Erro ao buscar seller \(sellerId): \(error.localizedDescription)")
                                            return Empty().eraseToAnyPublisher()
                                    }
                                    .eraseToAnyPublisher()
                            }
                            
                            return Publishers.MergeMany(publishers)
                                .collect()
                                .eraseToAnyPublisher()
                        }
                        .receive(on: DispatchQueue.main)
                        .sink { [weak self] completion in
                            self?.isLoading = false
                            if case .failure(let error) = completion {
                                print("❌ Erro: \(error.localizedDescription)")
                                self?.loadMockSellers()
                            }
                        } receiveValue: { [weak self] sellers in
                            print("✅ Total sellers: \(sellers.count)")
                            
                           //MARK: - FILTER
                                let visibleSellers = sellers.filter { $0.isOnline }
                                
                                for seller in visibleSellers {
                                    print("📍 \(seller.businessName): \(seller.currentLocation?.latitude ?? 0), \(seller.currentLocation?.longitude ?? 0) | Online: \(seller.isOnline)")
                                }
                                
                                self?.nearbySellers = visibleSellers
                                
                                if let buyerLoc = self?.buyerLocation {
                                    let userLocation = Location(
                                        latitude: buyerLoc.coordinate.latitude,
                                        longitude: buyerLoc.coordinate.longitude
                                    )
                                    self?.calculateDistances(from: userLocation)
                                }
                                
                                if !visibleSellers.isEmpty {
                                    self?.extractCategories(from: visibleSellers)
                                }
                            }
                            .store(in: &cancellables)
                    }
                    
                    // Buscar localização para um seller
                    private func fetchLocationForSeller(_ seller: Seller) -> AnyPublisher<Seller, Error> {
                        let userPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(seller.id)"
                        let ref = Database.database().reference().child(userPath).child("currentLocation")
                        
                        return Future<Seller, Error> { promise in
                            ref.observeSingleEvent(of: .value) { (snapshot: DataSnapshot) in
                                var updatedSeller = seller
                                if snapshot.exists(),
                                   let dict = snapshot.value as? [String: Any],
                                   let latitude = dict["latitude"] as? Double,
                                   let longitude = dict["longitude"] as? Double {
                                    updatedSeller.currentLocation = Location(
                                        latitude: latitude,
                                        longitude: longitude,
                                        address: dict["address"] as? String,
                                        placeName: dict["placeName"] as? String
                                    )
                                }
                                promise(.success(updatedSeller))
                            } withCancel: { (error: Error) in
                                promise(.success(seller))
                            }
                        }
                        .eraseToAnyPublisher()
                    }


    private func calculateDistances(from userLocation: Location) {
        for i in 0..<self.nearbySellers.count {
            if let sellerLocation = self.nearbySellers[i].currentLocation {
                let distance = calculateDistance(from: userLocation, to: sellerLocation)
                self.nearbySellers[i].distance = distance
            }
        }
        sortSellers()
    }
    
    private func calculateDistance(from loc1: Location, to loc2: Location) -> Double {
        let lat1 = loc1.latitude * .pi / 180
        let lat2 = loc2.latitude * .pi / 180
        let lon1 = loc1.longitude * .pi / 180
        let lon2 = loc2.longitude * .pi / 180
        
        let dLat = lat2 - lat1
        let dLon = lon2 - lon1
        
        let a = sin(dLat/2) * sin(dLat/2) + cos(lat1) * cos(lat2) * sin(dLon/2) * sin(dLon/2)
        let c = 2 * atan2(sqrt(a), sqrt(1-a))
        
        return 6371 * c // Distância em km (raio da Terra)
    }
    
    private func extractCategories(from sellers: [Seller]) {
        var allCategories = Set<String>()
        
        for seller in sellers {
            let text = (seller.safeDescription + " " + seller.businessName).lowercased()
            
            if text.contains("lanche") || text.contains("hambúrguer") || text.contains("burger") {
                allCategories.insert("Lanches 🍔")
            }
            if text.contains("bebida") || text.contains("suco") || text.contains("refrigerante") {
                allCategories.insert("Bebidas 🥤")
            }
            if text.contains("doce") || text.contains("sobremesa") || text.contains("bolo") {
                allCategories.insert("Doces 🍰")
            }
            if text.contains("salgado") || text.contains("coxinha") || text.contains("pastel") {
                allCategories.insert("Salgados 🥟")
            }
            if text.contains("saudável") || text.contains("natural") || text.contains("fit") {
                allCategories.insert("Saudável 🥗")
            }
            if text.contains("praia") || text.contains("mar") {
                allCategories.insert("Praia 🏖️")
            }
        }
        
        if !allCategories.isEmpty {
            categories = Array(allCategories).sorted()
        }
    }
    
    private func sortSellers() {
        switch sortBy {
        case .distance:
            nearbySellers.sort { ($0.distance ?? .infinity) < ($1.distance ?? .infinity) }
        case .rating:
            nearbySellers.sort { $0.safeRating > $1.safeRating }
        case .name:
            nearbySellers.sort { $0.businessName < $1.businessName }
        }
    }
    
    private func loadMockSellers() {
            print("📦 Carregando dados mockados")
            self.nearbySellers = [
                Seller(
                    id: "mock1", userId: "mock1", businessName: "Lanches do Zé",
                    description: "Os melhores lanches", isOnline: true,
                    currentLocation: Location(latitude: -23.5505, longitude: -46.6333, address: "Rua Augusta, 123"),
                    schedules: [], rating: 4.5, totalReviews: 42, isAvailableNow: true
                ),
                Seller(
                    id: "mock2", userId: "mock2", businessName: "Doces da Maria",
                    description: "Doces caseiros", isOnline: true,
                    currentLocation: Location(latitude: -23.5510, longitude: -46.6340, address: "Rua Oscar Freire, 500"),
                    schedules: [], rating: 4.8, totalReviews: 28, isAvailableNow: true
                )
            ]
            
            if let buyerLoc = buyerLocation {
                let userLocation = Location(latitude: buyerLoc.coordinate.latitude, longitude: buyerLoc.coordinate.longitude)
                calculateDistances(from: userLocation)
            } else {
                for i in 0..<self.nearbySellers.count {
                    self.nearbySellers[i].distance = Double.random(in: 0.5...5.0)
                }
            }
            
            self.isLoading = false
        }
        
        func refreshLocation() {
            loadNearbySellers()
        }
    }
