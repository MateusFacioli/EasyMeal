//
//  BuyerProfileViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import Foundation
import FirebaseAuth

class BuyerProfileViewModel: ObservableObject {
    @Published var user: UserModel?
    @Published var buyer: Buyer?
    @Published var totalOrders = 0
    @Published var totalFavorites = 0
    @Published var totalRatings = 0
    @Published var searchRadius: Double = 1000
    @Published var notificationsEnabled = true
    @Published var preferredPayment: String? = "PIX"
    @Published var recentOrders: [OrderModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }
    
    func loadBuyerProfile(userId: String) {
        print("📦 BuyerProfileViewModel: Carregando perfil para userId: \(userId)")
        isLoading = true
        errorMessage = nil
        
        // Paths
        let userPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/buyers/\(userId)/buyerProfile"
        
        // 1. Buscar UserModel primeiro
        databaseService.fetch(path: userPath)
            .flatMap { (userModel: UserModel) -> AnyPublisher<(UserModel, Buyer?), Error> in
                print("✅ UserModel carregado: \(userModel.name)")
                
                // 2. Tentar buscar Buyer profile (pode não existir ainda)
                return self.databaseService.fetch(path: buyerProfilePath)
                    .map { (buyer: Buyer) -> (UserModel, Buyer?) in
                        print("✅ Buyer profile carregado")
                        return (userModel, buyer)
                    }
                    .catch { error -> AnyPublisher<(UserModel, Buyer?), Error> in
                        // Se não existir buyerProfile, criar um padrão
                        print("⚠️ Buyer profile não encontrado, criando padrão")
                        let defaultBuyer = Buyer(
                            id: userId,
                            userId: userId,
                            searchRadius: 1000,
                            notificationPreferences: NotificationPreferences()
                        )
                        return Just((userModel, defaultBuyer))
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("❌ Error loading buyer profile: \(error)")
                    self?.errorMessage = "Erro ao carregar perfil: \(error.localizedDescription)"
                }
            } receiveValue: { [weak self] (userModel, buyer) in
                print("✅ Perfil completo carregado")
                self?.user = userModel
                self?.buyer = buyer
                self?.searchRadius = buyer?.searchRadius ?? 1000
                self?.notificationsEnabled = buyer?.notificationPreferences?.favoriteSellerOnline ?? true
                
                // Carregar dados adicionais
                self?.loadStatistics(userId: userId)
                self?.loadRecentOrders(userId: userId)
            }
            .store(in: &cancellables)
    }
    
    func updateBuyerPreferences(searchRadius: Double? = nil, notifications: NotificationPreferences? = nil) {
        guard let userId = user?.id else { return }
        
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/buyers/\(userId)/buyerProfile"
        
        var updatedBuyer = buyer ?? Buyer(id: userId, userId: userId)
        
        if let radius = searchRadius {
            updatedBuyer.searchRadius = radius
        }
        
        if let notif = notifications {
            updatedBuyer.notificationPreferences = notif
        }
        
        databaseService.save(updatedBuyer, path: buyerProfilePath)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("❌ Erro ao salvar preferências: \(error)")
                }
            } receiveValue: { [weak self] _ in
                print("✅ Preferências salvas com sucesso")
                self?.buyer = updatedBuyer
                self?.searchRadius = updatedBuyer.searchRadius ?? 1000
                self?.notificationsEnabled = updatedBuyer.notificationPreferences?.favoriteSellerOnline ?? true
            }
            .store(in: &cancellables)
    }
    
    private func loadStatistics(userId: String) {
        // TODO: Carregar estatísticas reais do Firebase
        self.totalOrders = 8
        self.totalFavorites = 3
        self.totalRatings = 5
    }
    
    private func loadRecentOrders(userId: String) {
        // TODO: Carregar pedidos reais do Firebase
        self.recentOrders = [
            OrderModel(
                id: "ORD001",
                sellerId: "SELLER001",
                sellerName: "Lanches do Zé",
                customerId: userId,
                customerName: user?.name ?? "Cliente",
                customerPhone: user?.phone ?? "",
                items: [],
                total: 25.50,
                status: .delivered,
                paymentMethod: "PIX",
                notes: nil,
                createdAt: Date().addingTimeInterval(-86400),
                estimatedDeliveryTime: 45
            ),
            OrderModel(
                id: "ORD002",
                sellerId: "SELLER002",
                sellerName: "Doces da Maria",
                customerId: userId,
                customerName: user?.name ?? "Cliente",
                customerPhone: user?.phone ?? "",
                items: [],
                total: 15.00,
                status: .preparing,
                paymentMethod: "Cartão",
                notes: nil,
                createdAt: Date(),
                estimatedDeliveryTime: 45
            )
        ]
    }
}
