//
//  SellerProfileViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseDatabase

class SellerProfileViewModel: ObservableObject {
    @Published var seller: Seller?
    @Published var user: UserModel?
    @Published var isOnline = false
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
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService(),
         locationService: LocationServiceProtocol = LocationService()) {
        self.databaseService = databaseService
        self.locationService = locationService
    }
    
    func loadSellerProfile(userId: String) {
        state = .loading
        isLoading = true
        print("📦 Carregando perfil do seller: \(userId)")
        
        let sellerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.fetch(path: sellerProfilePath)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("❌ Error loading seller profile: \(error)")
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
        
        let sellerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        if online {
            updateCurrentLocationAndGoOnline(userId: userId, profilePath: sellerProfilePath)
        } else {
            databaseService.update(path: sellerProfilePath, data: [
                "isOnline": false,
                "isAvailableNow": false
            ])
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao atualizar status: \(error)")
                }
            } receiveValue: { [weak self] _ in
                print("✅ Status: Offline")
                self?.isOnline = false
                self?.seller?.isOnline = false
                self?.seller?.isAvailableNow = false
            }
            .store(in: &cancellables)
        }
    }
    
    private func updateCurrentLocationAndGoOnline(userId: String, profilePath: String) {
        locationService.getCurrentLocation()
            .flatMap { [weak self] location -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: NSError()).eraseToAnyPublisher()
                }
                
                let userPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)"
                let locationData: [String: Any] = [
                    "currentLocation": [
                        "latitude": location.latitude,
                        "longitude": location.longitude,
                        "address": location.address ?? "",
                        "placeName": location.placeName ?? ""
                    ]
                ]
                
                return self.databaseService.update(path: userPath, data: locationData)
            }
            .flatMap { [weak self] _ -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: NSError()).eraseToAnyPublisher()
                }
                
                return self.databaseService.update(path: profilePath, data: [
                    "isOnline": true,
                    "isAvailableNow": true
                ])
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao ficar online: \(error)")
                }
            } receiveValue: { [weak self] _ in
                print("✅ Status: Online - Localização atualizada!")
                self?.isOnline = true
                self?.seller?.isOnline = true
                self?.seller?.isAvailableNow = true
                NotificationCenter.default.post(name: .sellerDidBecomeOnline, object: nil)
            }
            .store(in: &cancellables)
    }
    
    func updateDescription(_ description: String) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        let sellerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.update(path: sellerProfilePath, data: ["description": description])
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
