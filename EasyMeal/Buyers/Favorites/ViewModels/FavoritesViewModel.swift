//
//  FavoritesViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import Foundation
import FirebaseAuth
import FirebaseDatabase

class FavoritesViewModel: ObservableObject {
    @Published var favoriteSellers: [Seller] = []
    @Published var categories: [String] = ["Lanches 🍔", "Bebidas 🥤", "Doces 🍰", "Salgados 🥟", "Saudável 🥗"]
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isEmpty = false
    
    private let databaseService: DatabaseServiceProtocol
    private let sellerRepository: SellerRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var statusReferences: [String: DatabaseReference] = [:]
    private var statusHandles: [String: DatabaseHandle] = [:]
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
        self.sellerRepository = SellerRepository(databaseService: databaseService)

        NotificationCenter.default.publisher(for: .sellerAvailabilityChanged)
            .compactMap { notification -> (String, Bool, Bool)? in
                guard
                    let payload = notification.object as? [String: Any],
                    let sellerId = payload["sellerId"] as? String
                else {
                    return nil
                }

                let isOnline = Self.booleanValue(payload["isOnline"]) ?? false
                let isAvailableNow = isOnline && (Self.booleanValue(payload["isAvailableNow"]) ?? isOnline)
                return (sellerId, isOnline, isAvailableNow)
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sellerId, isOnline, isAvailableNow in
                self?.updateSellerStatus(
                    sellerId: sellerId,
                    isOnline: isOnline,
                    isAvailableNow: isAvailableNow
                )
            }
            .store(in: &cancellables)
    }
    
    func loadFavoriteSellers() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("⚠️ FavoritesViewModel: Usuário não autenticado")
            errorMessage = "Faça login para ver seus favoritos"
            isLoading = false
            return
        }
        
        print("⭐ Carregando favoritos para: \(userId)")
        isLoading = true
        errorMessage = nil
        
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(userId)/buyerProfile"
        
        databaseService.fetch(path: buyerProfilePath)
            .flatMap { [weak self] (buyer: Buyer) -> AnyPublisher<[Seller], Never> in
                guard let self else {
                    return Just([]).eraseToAnyPublisher()
                }
                
                guard let favoriteIds = buyer.favoriteSellerIds, !favoriteIds.isEmpty else {
                    return Just([]).eraseToAnyPublisher()
                }

                let publishers = favoriteIds.map { sellerId in
                    self.sellerRepository.fetchSeller(userId: sellerId)
                        .catch { error -> AnyPublisher<Seller, Never> in
                            print("⚠️ Favorito \(sellerId) indisponível: \(error.localizedDescription)")
                            return Empty<Seller, Never>().eraseToAnyPublisher()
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
                    print("❌ Erro ao carregar favoritos: \(error)")
                    self?.errorMessage = "Erro ao carregar favoritos"
                    self?.isEmpty = true
                }
            } receiveValue: { [weak self] sellers in
                print("✅ Favoritos carregados: \(sellers.count) sellers")
                self?.favoriteSellers = sellers
                self?.isEmpty = sellers.isEmpty
                self?.isLoading = false
                
                if !sellers.isEmpty {
                    self?.extractCategories(from: sellers)
                    self?.startSellerStatusListeners(for: sellers.map(\.id))
                }
            }
            .store(in: &cancellables)
    }
    
    private func startSellerStatusListeners(for sellerIds: [String]) {
        stopSellerStatusListeners()

        for sellerId in sellerIds {
            let path = SellerRepository.configsPath(userId: sellerId)
            let reference = FirebaseService.shared.database.reference().child(path)
            let handle = reference.observe(.value) { [weak self] snapshot, _ in
                let values = Self.stringKeyedValues(from: snapshot.value)
                let isOnline = Self.booleanValue(values["isOnline"]) ?? false
                let configuredAvailability = Self.booleanValue(values["isAvailableNow"])
                let isAvailableNow = isOnline && (configuredAvailability ?? isOnline)

                DispatchQueue.main.async {
                    self?.updateSellerStatus(
                        sellerId: sellerId,
                        isOnline: isOnline,
                        isAvailableNow: isAvailableNow
                    )
                }
            }

            statusReferences[sellerId] = reference
            statusHandles[sellerId] = handle
        }
    }

    private func stopSellerStatusListeners() {
        for (sellerId, reference) in statusReferences {
            if let handle = statusHandles[sellerId] {
                reference.removeObserver(withHandle: handle)
            }
        }

        statusReferences.removeAll()
        statusHandles.removeAll()
    }

    private func updateSellerStatus(
        sellerId: String,
        isOnline: Bool,
        isAvailableNow: Bool
    ) {
        guard let index = favoriteSellers.firstIndex(where: { $0.id == sellerId }) else {
            return
        }

        favoriteSellers[index].isOnline = isOnline
        favoriteSellers[index].isAvailableNow = isAvailableNow
    }

    private static func stringKeyedValues(from value: Any?) -> [String: Any] {
        if let values = value as? [String: Any] {
            return values
        }

        guard let values = value as? [AnyHashable: Any] else {
            return [:]
        }

        return values.reduce(into: [String: Any]()) { result, item in
            if let key = item.key as? String {
                result[key] = item.value
            }
        }
    }

    private static func booleanValue(_ value: Any?) -> Bool? {
        if let value = value as? Bool {
            return value
        }

        if let value = value as? NSNumber {
            return value.boolValue
        }

        if let value = value as? String {
            switch value.lowercased() {
            case "true", "1", "yes":
                return true
            case "false", "0", "no":
                return false
            default:
                return nil
            }
        }

        return nil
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
        }
        
        if !allCategories.isEmpty {
            categories = Array(allCategories).sorted()
        }
    }
    
    deinit {
        stopSellerStatusListeners()
    }

    func removeFromFavorites(sellerId: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(userId)/buyerProfile"
        
        databaseService.fetch(path: buyerProfilePath)
            .flatMap { [weak self] (buyer: Buyer) -> AnyPublisher<Void, Error> in
                var updatedBuyer = buyer
                updatedBuyer.favoriteSellerIds = (updatedBuyer.favoriteSellerIds ?? [])
                    .filter { $0 != sellerId }
                
                return self?.databaseService.save(updatedBuyer, path: buyerProfilePath) ??
                    Empty().eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao remover favorito: \(error)")
                }
            } receiveValue: { [weak self] _ in
                print("✅ Removido dos favoritos")
                self?.favoriteSellers.removeAll { $0.id == sellerId }
                self?.isEmpty = self?.favoriteSellers.isEmpty ?? true
            }
            .store(in: &cancellables)
    }
}
