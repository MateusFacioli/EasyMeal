//
//  FavoritesViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import Foundation
import FirebaseAuth

class FavoritesViewModel: ObservableObject {
    @Published var favoriteSellers: [Seller] = []
    @Published var categories: [String] = ["Lanches 🍔", "Bebidas 🥤", "Doces 🍰", "Salgados 🥟", "Saudável 🥗"]
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isEmpty = false
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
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
                guard let self = self else {
                    return Just([]).eraseToAnyPublisher()
                }
                
                guard let favoriteIds = buyer.favoriteSellerIds, !favoriteIds.isEmpty else {
                    print("ℹ️ Nenhum favorito encontrado")
                    return Just([]).eraseToAnyPublisher()
                }
                
                print("📋 Buscando \(favoriteIds.count) sellers favoritos")
                
                // Buscar cada seller favorito
                let publishers = favoriteIds.compactMap { sellerId -> AnyPublisher<Seller, Never>? in
                    let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(sellerId)"
                    return self.databaseService.fetch(path: path)
                        .catch { error -> AnyPublisher<Seller, Never> in
                            print("⚠️ Seller \(sellerId) não encontrado: \(error)")
                            return Empty<Seller, Never>().eraseToAnyPublisher()
                        }
                        .eraseToAnyPublisher()
                }
                
                if publishers.isEmpty {
                    return Just([]).eraseToAnyPublisher()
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
                }
            }
            .store(in: &cancellables)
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
    
    func removeFromFavorites(sellerId: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(userId)/buyerProfile"
        
        databaseService.fetch(path: buyerProfilePath)
            .flatMap { [weak self] (buyer: Buyer) -> AnyPublisher<Void, Error> in
                var updatedBuyer = buyer
                updatedBuyer.favoriteSellerIds?.removeAll { $0 == sellerId }
                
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
