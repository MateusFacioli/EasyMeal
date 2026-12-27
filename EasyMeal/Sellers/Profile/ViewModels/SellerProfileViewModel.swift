//
//  SellerProfileViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import Foundation
import Combine
import CoreLocation
import FirebaseAuth
import FirebaseDatabase

class SellerProfileViewModel: ObservableObject {
    @Published var seller: Seller?
    @Published var user: UserModel?
    @Published var isOnline = false
    @Published var isUpdatingOnlineStatus = false
    @Published var totalSales = 0
    @Published var totalCustomers = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var state: SellerProfileState = .loading

    
    var hasSchedules: Bool {
        return seller?.hasSchedules ?? false
    }
    
    var hasMenu: Bool {
        return seller?.hasMenu ?? false
    }
    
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
    
    func loadSellerProfile(userId: String) {
        state = .loading
        isLoading = true
        print("📦 Carregando perfil do seller: \(userId)")
        
        sellerRepository.fetchSeller(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("❌ Erro ao carregar perfil do seller: \(error)")
                    self?.state = .error(error.localizedDescription)
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] (seller: Seller) in
                print("✅ Perfil do seller carregado: \(seller.businessName)")
                self?.seller = seller
                self?.isOnline = seller.isOnline
                self?.loadStatistics()
                self?.state = .loaded
            }
            .store(in: &cancellables)
    }
    
    private func loadStatistics() {
        totalSales = 42
        totalCustomers = 15
    }
    
    func updateOnlineStatus(_ online: Bool) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }

        isUpdatingOnlineStatus = true
        errorMessage = nil
        
        let configsPath = SellerRepository.configsPath(userId: userId)
        
        if online {
            updateCurrentLocationAndGoOnline(configsPath: configsPath)
        } else {
            let offlineData: [String: Any] = [
                "isOnline": false,
                "isAvailableNow": false
            ]
            databaseService.update(path: configsPath, data: offlineData)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] completion in
                    if case .failure(let error) = completion {
                        print("❌ Erro ao atualizar status: \(error)")
                        self?.isUpdatingOnlineStatus = false
                        self?.errorMessage = error.localizedDescription
                    }
                } receiveValue: { [weak self] _ in
                    print("✅ Status: Offline")
                    self?.isUpdatingOnlineStatus = false
                    self?.isOnline = false
                    self?.seller?.isOnline = false
                    self?.seller?.isAvailableNow = false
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
    
    private func updateCurrentLocationAndGoOnline(configsPath: String) {
        let onlineData: [String: Any] = [
            "isOnline": true,
            "isAvailableNow": true
        ]
        
        // O status é confirmado primeiro. A localização não bloqueia o online.
        databaseService.update(path: configsPath, data: onlineData)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao ficar online: \(error)")
                    self?.isUpdatingOnlineStatus = false
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] _ in
                print("✅ Status: Online")
                self?.isUpdatingOnlineStatus = false
                self?.isOnline = true
                self?.seller?.isOnline = true
                self?.seller?.isAvailableNow = true
                NotificationCenter.default.post(
                    name: .sellerAvailabilityChanged,
                    object: [
                        "sellerId": FirebaseService.shared.currentUser?.uid ?? "",
                        "isOnline": true,
                        "isAvailableNow": true
                    ]
                )
                NotificationCenter.default.post(name: .sellerDidBecomeOnline, object: nil)
                self?.updateLocationInBackground(configsPath: configsPath)
            }
            .store(in: &cancellables)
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
    
    private func canUseLastKnownLocation(after error: Error) -> Bool {
        if let coreLocationError = error as? CLError {
            return coreLocationError.code == .locationUnknown
        }

        let nsError = error as NSError
        return nsError.domain == "LocationService" && nsError.code == -5
    }

    func updateDescription(_ description: String) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        let profilePath = SellerRepository.profilePath(userId: userId)
        
        databaseService.update(path: profilePath, data: ["description": description])
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao salvar descrição: \(error)")
                }
            } receiveValue: { [weak self] _ in
                print("✅ Descrição salva com sucesso!")
                self?.seller?.description = description
            }
            .store(in: &cancellables)
    }
}
