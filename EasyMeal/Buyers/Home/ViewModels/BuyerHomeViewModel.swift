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
import FirebaseAuth

class BuyerHomeViewModel: ObservableObject {
    @Published var nearbySellers: [Seller] = []
    @Published var categories: [String] = ["Lanches 🍔", "Bebidas 🥤", "Doces 🍫", "Salgados 🥨", "Saudável 🏋️‍♂️", "Praia 🏖️"]
    @Published var isLoading = false
    @Published var searchRadius: Double = 1000 // 1km default
    @Published var showOnlyOpen = true
    @Published var sortBy: SortOption = .distance
    @Published var buyerLocation: CLLocation?
    @Published var errorMessage: String?
    @Published var refreshTrigger = UUID()
    @Published var favoriteSellerIds: Set<String> = []

    private let databaseService: DatabaseServiceProtocol
    private let locationService: LocationServiceProtocol
    private let sellerRepository: SellerRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var sellersObserver: DatabaseHandle?
    private var previousAvailabilityBySeller: [String: Bool] = [:]
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService(),
         locationService: LocationServiceProtocol = LocationService(),
         sellerRepository: SellerRepositoryProtocol? = nil) {
        self.databaseService = databaseService
        self.locationService = locationService
        self.sellerRepository = sellerRepository ?? SellerRepository(databaseService: databaseService)
    }

private enum BuyerHomeError: Error {
    case unavailable
}
    
    func loadNearbySellers() {
        isLoading = true
        errorMessage = nil
        loadFavoriteSellerIds()

        let sellersPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)"
        Future<[String], Error> { promise in
            Database.database().reference().child(sellersPath)
                .observeSingleEvent(of: .value) { snapshot in
                    let ids = snapshot.children.compactMap { ($0 as? DataSnapshot)?.key }
                    promise(.success(ids))
                } withCancel: { error in
                    promise(.failure(error))
                }
        }
        .flatMap { [weak self] sellerIds -> AnyPublisher<[Seller], Error> in
            guard let self, !sellerIds.isEmpty else {
                return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
            }

            return self.loadSellersByIds(sellerIds)
        }
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            self?.isLoading = false
            if case .failure(let error) = completion {
                self?.errorMessage = error.localizedDescription
                self?.nearbySellers = []
            }
        } receiveValue: { [weak self] sellers in
            guard let self else { return }

            self.nearbySellers = sellers
            self.calculateDistancesIfPossible()
            self.extractCategories(from: sellers.filter { $0.isOnline && $0.isAvailableNow })
            self.startRealtimeListener()
        }
        .store(in: &cancellables)

        // O mapa não depende do término do carregamento dos comerciantes.
        locationService.getCurrentLocation()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = nil
                    print("⚠️ Localização do cliente indisponível; exibindo comerciantes sem filtro de distância: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] userLocation in
                guard let self else { return }

                self.buyerLocation = CLLocation(
                    latitude: userLocation.latitude,
                    longitude: userLocation.longitude
                )
                self.calculateDistancesIfPossible()
            }
            .store(in: &cancellables)
    }

    func isFavorite(sellerId: String) -> Bool {
        favoriteSellerIds.contains(sellerId)
    }

    func toggleFavorite(sellerId: String) {
        guard let buyerId = Auth.auth().currentUser?.uid else { return }

        let buyerPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(buyerId)/buyerProfile"

        databaseService.fetch(path: buyerPath)
            .flatMap { [weak self] (buyer: Buyer) -> AnyPublisher<Set<String>, Error> in
                guard let self else {
                    return Fail(error: BuyerHomeError.unavailable).eraseToAnyPublisher()
                }

                var updatedBuyer = buyer
                var ids = Set(updatedBuyer.favoriteSellerIds ?? [])

                if ids.contains(sellerId) {
                    ids.remove(sellerId)
                } else {
                    ids.insert(sellerId)
                }

                updatedBuyer.favoriteSellerIds = Array(ids)
                return self.databaseService.save(updatedBuyer, path: buyerPath)
                    .map { ids }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = "Não foi possível atualizar favoritos: \(error.localizedDescription)"
                }
            } receiveValue: { [weak self] ids in
                self?.favoriteSellerIds = ids
                NotificationCenter.default.post(name: .refreshBuyerProfile, object: sellerId)
            }
            .store(in: &cancellables)
    }

    private func loadFavoriteSellerIds() {
        guard let buyerId = Auth.auth().currentUser?.uid else { return }

        let buyerPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(buyerId)/buyerProfile"
        databaseService.fetch(path: buyerPath)
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] (buyer: Buyer) in
                self?.favoriteSellerIds = Set(buyer.favoriteSellerIds ?? [])
            }
            .store(in: &cancellables)
    }

    private func calculateDistancesIfPossible() {
        guard let buyerLocation else { return }

        let userLocation = Location(
            latitude: buyerLocation.coordinate.latitude,
            longitude: buyerLocation.coordinate.longitude
        )
        calculateDistances(from: userLocation)
    }
    
    // MARK: - Listener em Tempo Real
    func startRealtimeListener() {
        // Remove listener anterior se existir
        if let handle = sellersObserver {
            Database.database().reference().removeObserver(withHandle: handle)
        }
        
        let sellersPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)"
        let ref = Database.database().reference().child(sellersPath)
        
        print("👂 Iniciando listener em tempo real em: \(sellersPath)")
        
        sellersObserver = ref.observe(.value) { [weak self] (snapshot: DataSnapshot) in
            guard let self = self,
                  let dict = snapshot.value as? [String: Any] else {
                print("⚠️ Listener: sem dados")
                return
            }
            
            let sellerIds = Array(dict.keys)
            print("🔄 Listener: \(sellerIds.count) sellers detectados")
            
            self.loadSellersByIds(sellerIds)
                .receive(on: DispatchQueue.main)
                .sink { completion in
                    if case .failure(let error) = completion {
                        print("❌ Listener erro: \(error)")
                    }
                } receiveValue: { [weak self] sellers in
                    guard let self = self else { return }
                    let onlineSellers = sellers.filter { $0.isOnline && $0.isAvailableNow }

                    for seller in sellers {
                        let isAvailable = seller.isOnline && seller.isAvailableNow
                        let wasAvailable = self.previousAvailabilityBySeller[seller.id]
                        let pendingKey = "pendingOfflineFavorite_\(seller.id)"

                        if wasAvailable == false,
                           isAvailable,
                           UserDefaults.standard.bool(forKey: pendingKey) {
                            UserDefaults.standard.removeObject(forKey: pendingKey)
                            NotificationCenter.default.post(
                                name: .sellerAvailabilityRestored,
                                object: seller.id
                            )
                        }

                        self.previousAvailabilityBySeller[seller.id] = isAvailable
                    }

                    print("🔄 Listener: \(onlineSellers.count) online, \(sellers.count - onlineSellers.count) offline")
                    
                    self.objectWillChange.send()
                    self.nearbySellers = sellers
                    self.refreshTrigger = UUID()
                    
                    if let buyerLoc = self.buyerLocation {
                        let userLocation = Location(
                            latitude: buyerLoc.coordinate.latitude,
                            longitude: buyerLoc.coordinate.longitude
                        )
                        self.calculateDistances(from: userLocation)
                    }
                    
                    if !onlineSellers.isEmpty {
                        self.extractCategories(from: onlineSellers)
                    }
                }
                .store(in: &self.cancellables)
        }
    }
    
    func stopRealtimeListener() {
        if let handle = sellersObserver {
            Database.database().reference().removeObserver(withHandle: handle)
            sellersObserver = nil
            print("👂 Listener removido")
        }
    }
    
    // MARK: - Carregar Sellers por IDs
    private func loadSellersByIds(_ ids: [String]) -> AnyPublisher<[Seller], Error> {
        let publishers = ids.map { sellerId in
            sellerRepository.fetchSeller(userId: sellerId)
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

    // MARK: - Cálculo de Distâncias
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
    
    // MARK: - Categorias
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
    
    // MARK: - Ordenação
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
    
    func refreshLocation() {
        loadNearbySellers()
    }
    
    // MARK: - Cleanup
    deinit {
        stopRealtimeListener()
    }
}
