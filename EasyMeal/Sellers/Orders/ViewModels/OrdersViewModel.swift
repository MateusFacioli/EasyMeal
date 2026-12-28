//
//  OrdersViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import FirebaseAuth
import Foundation

class OrdersViewModel: ObservableObject {
    @Published var orders: [OrderModel] = []
    @Published var isLoading = false
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService

        NotificationCenter.default.publisher(for: .orderCreated)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.loadOrders(refresh: true)
            }
            .store(in: &cancellables)
    }
    
    func loadOrders(refresh: Bool = false) {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }
        
        isLoading = true

        databaseService.fetchAll(path: Constants.FirebasePaths.orders)
            .map { (allOrders: [OrderModel]) in
                allOrders
                    .filter { $0.sellerId == userId }
                    .sorted { $0.createdAt > $1.createdAt }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("Error loading seller orders: \(error)")
                }
            } receiveValue: { [weak self] orders in
                self?.orders = orders
            }
            .store(in: &cancellables)
    }
    
    func updateOrderStatus(_ orderId: String, to status: OrderStatus) {
        // Atualizar localmente
        if let index = orders.firstIndex(where: { $0.id == orderId }) {
            orders[index].status = status
        }
        
        // Atualizar no Firebase
        let data: [String: Any] = [
            "status": status.rawValue,
            "updatedAt": Date().timeIntervalSince1970
        ]
        
        databaseService.update(path: "\(Constants.FirebasePaths.orders)/\(orderId)", data: data)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error updating order: \(error)")
                }
            } receiveValue: { }
            .store(in: &cancellables)
    }
}
