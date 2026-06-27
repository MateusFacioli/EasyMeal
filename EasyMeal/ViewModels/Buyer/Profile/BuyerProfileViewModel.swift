//
//  BuyerProfileViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import Foundation
import FirebaseAuth

enum ProfileState {
    case loading
    case loaded(UserModel)
    case error(String)
    case empty
}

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
    @Published var state: ProfileState = .loading
    @Published var isUploadingImage = false
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }
    
    func loadBuyerProfile(userId: String) {
        print("📦 BuyerProfileViewModel: Carregando perfil para userId: \(userId)")
        
        DispatchQueue.main.async {
            self.state = .loading
            self.isLoading = true
            self.errorMessage = nil
        }
        
        let userPath = "\(Constants.FirebasePaths.users)/buyers/\(userId)"
        let buyerProfilePath = "\(Constants.FirebasePaths.users)/buyers/\(userId)/buyerProfile"
        
        // 1. Buscar UserModel
        databaseService.fetch(path: userPath)
            .flatMap { (userModel: UserModel) -> AnyPublisher<(UserModel, Buyer?), Error> in
                print("✅ UserModel carregado: \(userModel.name)")
                
                // 2. Buscar Buyer profile
                return self.databaseService.fetch(path: buyerProfilePath)
                    .map { buyer -> (UserModel, Buyer?) in
                        print("✅ Buyer profile carregado")
                        return (userModel, buyer)
                    }
                    .catch { error -> AnyPublisher<(UserModel, Buyer?), Error> in
                        print("⚠️ Buyer profile não encontrado, usando padrão")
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
                if case .failure(let error) = completion {
                    print("❌ Erro ao carregar perfil: \(error)")
                    self?.state = .error("Erro ao carregar: \(error.localizedDescription)")
                    self?.errorMessage = error.localizedDescription
                    self?.isLoading = false
                }
            } receiveValue: { [weak self] (userModel, buyer) in
                print("✅ Perfil completo carregado")
                self?.user = userModel
                self?.buyer = buyer
                self?.searchRadius = buyer?.searchRadius ?? 1000
                self?.notificationsEnabled = buyer?.notificationPreferences?.favoriteSellerOnline ?? true
                self?.isLoading = false
                self?.state = .loaded(userModel)
                print("🔄 State alterado para: .loaded")
                
                // Dados mockados
                self?.totalOrders = 8
                self?.totalFavorites = 3
                self?.totalRatings = 5
                
                // Carregar pedidos em background (não bloqueia)
                self?.loadMockOrdersAsync(userId: userId)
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
    
    private func loadMockOrdersAsync(userId: String) {
        // Simular carregamento assíncrono
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.recentOrders = [
                OrderModel(
                    id: "ORD001",
                    sellerId: "SELLER001",
                    sellerName: "Lanches do Zé",
                    customerId: userId,
                    customerName: self?.user?.name ?? "Cliente",
                    customerPhone: self?.user?.phone ?? "",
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
                    customerName: self?.user?.name ?? "Cliente",
                    customerPhone: self?.user?.phone ?? "",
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
}
