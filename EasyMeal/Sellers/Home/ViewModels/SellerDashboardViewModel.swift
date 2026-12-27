//
//  SellerDashboardViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine
import FirebaseAuth

class SellerDashboardViewModel: ObservableObject {
    @Published var isOnline = false
    @Published var todayOrders = 0
    @Published var todayRevenue = "R$ 0,00"
    @Published var newCustomers = 0
    @Published var recentOrders: [OrderPreview] = []
    @Published var todaySchedules: [Schedule] = []
    @Published var revenueChange: String? = nil
    @Published var customersChange: String? = nil
    @Published var formattedRating = "0.0"
    
    private let databaseService: DatabaseServiceProtocol
    private let locationService: LocationServiceProtocol
    private let sellerRepository: SellerRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService(),
         locationService: LocationServiceProtocol = LocationService(),
         sellerRepository: SellerRepositoryProtocol? = nil) {
        self.databaseService = databaseService
        self.locationService = locationService
        self.sellerRepository = sellerRepository ?? SellerRepository(databaseService: databaseService)
    }
    
    func loadDashboardData() {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        // Carregar dados do vendedor
        loadSellerData(userId: userId)
        
        // Carregar pedidos
        loadOrders(userId: userId)
        
        // Carregar horários
        loadSchedules(userId: userId)
    }
    
    private func loadSellerData(userId: String) {
        sellerRepository.fetchSeller(userId: userId)
            .receive(on: RunLoop.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error loading seller data: \(error)")
                }
            } receiveValue: { [weak self] (seller: Seller) in
                self?.isOnline = seller.isOnline
                self?.formattedRating = seller.formattedRating
            }
            .store(in: &cancellables)
    }
    
    private func loadOrders(userId: String) {
        //MARK: TODO MATT Implementar carregamento de pedidos
        // Por enquanto, dados mockados
        self.recentOrders = [
            OrderPreview(
                id: "ORD001",
                customerName: "João Silva",
                total: 25.50,
                status: .pending,
                createdAt: Date()
            ),
            OrderPreview(
                id: "ORD002",
                customerName: "Maria Santos",
                total: 18.75,
                status: .confirmed,
                createdAt: Date().addingTimeInterval(-3600)
            ),
            OrderPreview(
                id: "ORD003",
                customerName: "Pedro Oliveira",
                total: 32.00,
                status: .ready,
                createdAt: Date().addingTimeInterval(-7200)
            )
        ]
        
        self.todayOrders = 3
        self.todayRevenue = "R$ 76,25"
        self.newCustomers = 2
    }
    
    private func loadSchedules(userId: String) {
        sellerRepository.fetchSeller(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error loading schedules: \(error)")
                }
            } receiveValue: { [weak self] (seller: Seller) in
                let today = Calendar.current.component(.weekday, from: Date())
                self?.todaySchedules = seller.safeSchedules.filter { $0.dayOfWeek == today && $0.isActive }
            }
            .store(in: &cancellables)
    }
    
    func updateLocation() {
        locationService.getCurrentLocation()
            .receive(on: RunLoop.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error updating location: \(error)")
                }
            } receiveValue: { [weak self] location in
                self?.updateSellerLocation(location)
            }
            .store(in: &cancellables)
    }
    
    private func updateSellerLocation(_ location: Location) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        let locationData: [String: Any] = [
            "latitude": location.latitude,
            "longitude": location.longitude,
            "address": location.address ?? "",
            "placeName": location.placeName ?? ""
        ]
        
        databaseService.update(path: SellerRepository.configsPath(userId: userId), data: ["currentLocation": locationData])
            .receive(on: RunLoop.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error updating location: \(error)")
                } else {
                    print("Location updated successfully")
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
    
    func updateOnlineStatus(_ online: Bool) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        let configsPath = SellerRepository.configsPath(userId: userId)
        
        if online {
            let onlineData: [String: Any] = [
                "isOnline": true,
                "isAvailableNow": true
            ]
            
            databaseService.update(path: configsPath, data: onlineData)
                .receive(on: DispatchQueue.main)
                .sink { completion in
                    if case .failure(let error) = completion {
                        print("❌ Erro ao ficar online: \(error)")
                    }
                } receiveValue: { [weak self] _ in
                    print("✅ Status: Online")
                    self?.isOnline = true
                    NotificationCenter.default.post(
                        name: .sellerAvailabilityChanged,
                        object: [
                            "sellerId": userId,
                            "isOnline": true,
                            "isAvailableNow": true
                        ]
                    )
                    self?.updateLocationInBackground(configsPath: configsPath)
                }
                .store(in: &cancellables)
        } else {
            // Ficar offline
            databaseService.update(path: configsPath, data: [
                "isOnline": false,
                "isAvailableNow": false
            ])
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao ficar offline: \(error)")
                }
            } receiveValue: { _ in
                print("✅ Status: Offline")
                NotificationCenter.default.post(
                    name: .sellerAvailabilityChanged,
                    object: [
                        "sellerId": userId,
                        "isOnline": false,
                        "isAvailableNow": false
                    ]
                )
            }
            .store(in: &cancellables)
        }
    }
    
    private func updateLocationInBackground(configsPath: String) {
        locationService.getCurrentLocation()
            .flatMap { [weak self] location -> AnyPublisher<Void, Error> in
                guard let self else {
                    return Fail(error: NSError()).eraseToAnyPublisher()
                }
                
                let locationData: [String: Any] = [
                    "currentLocation": [
                        "latitude": location.latitude,
                        "longitude": location.longitude,
                        "address": location.address ?? "",
                        "placeName": location.placeName ?? ""
                    ]
                ]
                return self.databaseService.update(path: configsPath, data: locationData)
            }
            .sink { completion in
                if case .failure(let error) = completion {
                    print("⚠️ Localização não atualizada ao ficar online: \(error.localizedDescription)")
                }
            } receiveValue: { _ in
                print("📍 Localização atualizada após ficar online")
            }
            .store(in: &cancellables)
    }
}
