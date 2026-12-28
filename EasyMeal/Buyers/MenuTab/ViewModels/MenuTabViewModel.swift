//
//  MenuTabViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import Combine
import FirebaseAuth
import Foundation

final class MenuTabViewModel: ObservableObject {
    // MARK: - Published Menu State
    @Published var menus: [MenuModel] = []
    @Published var selectedMenuId: String?
    @Published var selectedCategory: String = "Todos"
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Published Cart / Order State
    @Published var itemQuantities: [String: Int] = [:]
    @Published var customerName: String = ""
    @Published var customerPhone: String = ""
    @Published var isSubmittingOrder = false
    @Published var showOrderConfirmationSheet = false
    @Published var showOrderSuccessAlert = false
    @Published var lastCreatedOrder: OrderModel?
    @Published var showOrderErrorAlert = false
    @Published var orderErrorMessage: String?

    private let menuRepository: MenuRepositoryProtocol
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private var loadedSellerId: String?

    init(
        menuRepository: MenuRepositoryProtocol = MenuRepository(),
        databaseService: DatabaseServiceProtocol = DatabaseService()
    ) {
        self.menuRepository = menuRepository
        self.databaseService = databaseService
    }

    // MARK: - Computed Properties

    var activeMenu: MenuModel? {
        if let selectedMenuId,
           let matched = menus.first(where: { $0.id == selectedMenuId }) {
            return matched
        }
        return menus.first
    }

    var categoriesForSelectedMenu: [String] {
        guard let activeMenu else { return ["Todos"] }
        return ["Todos"] + activeMenu.displayCategories
    }

    var filteredItems: [MenuItem] {
        guard let activeMenu else { return [] }
        if selectedCategory == "Todos" {
            return activeMenu.items
        }
        return activeMenu.items.filter { $0.category == selectedCategory }
    }

    private var allItemsById: [String: MenuItem] {
        var map: [String: MenuItem] = [:]
        for menu in menus {
            for item in menu.items {
                map[item.id] = item
            }
        }
        return map
    }

    var selectedMenuItemsWithQuantity: [(item: MenuItem, quantity: Int)] {
        let lookup = allItemsById
        return itemQuantities.compactMap { itemId, quantity in
            guard quantity > 0, let item = lookup[itemId], item.isAvailable else { return nil }
            return (item: item, quantity: quantity)
        }
        .sorted { $0.item.name.localizedCaseInsensitiveCompare($1.item.name) == .orderedAscending }
    }

    var selectedOrderItems: [OrderItem] {
        selectedMenuItemsWithQuantity.map { entry in
            OrderItem(
                menuItemId: entry.item.id,
                name: entry.item.name,
                quantity: entry.quantity,
                price: entry.item.price
            )
        }
    }

    var totalItemsCount: Int {
        selectedMenuItemsWithQuantity.reduce(0) { $0 + $1.quantity }
    }

    var orderTotal: Double {
        selectedMenuItemsWithQuantity.reduce(0.0) { $0 + ($1.item.price * Double($1.quantity)) }
    }

    var formattedOrderTotal: String {
        orderTotal.formattedAsCurrency
    }

    var estimatedPreparationTime: Int? {
        let maxTime = selectedMenuItemsWithQuantity.map { $0.item.preparationTime }.max()
        return maxTime
    }

    // MARK: - Loading

    func loadMenus(sellerId: String, forceRefresh: Bool = false) {
        if !forceRefresh, loadedSellerId == sellerId, !menus.isEmpty {
            return
        }

        if loadedSellerId != sellerId {
            itemQuantities = [:]
            selectedMenuId = nil
            selectedCategory = "Todos"
            loadedSellerId = sellerId
        }

        isLoading = true
        errorMessage = nil

        menuRepository.fetchMenus(for: sellerId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = "Não foi possível carregar o cardápio: \(error.localizedDescription)"
                }
            } receiveValue: { [weak self] fetchedMenus in
                guard let self else { return }
                let activeMenus = fetchedMenus.filter { $0.isActive }
                self.menus = activeMenus

                if let currentSelected = self.selectedMenuId,
                   activeMenus.contains(where: { $0.id == currentSelected }) {
                    // Mantém o cardápio selecionado
                } else {
                    self.selectedMenuId = activeMenus.first?.id
                    self.selectedCategory = "Todos"
                }

                // Remove itens indisponíveis ou removidos da seleção
                let validAvailableIds = Set(
                    activeMenus
                        .flatMap { $0.items }
                        .filter { $0.isAvailable }
                        .map { $0.id }
                )
                self.itemQuantities = self.itemQuantities.filter { validAvailableIds.contains($0.key) && $0.value > 0 }
            }
            .store(in: &cancellables)

        loadCurrentBuyerInfo()
    }

    func loadCurrentBuyerInfo() {
        guard let userId = FirebaseService.shared.currentUser?.uid else { return }

        let buyerPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.buyers)/\(userId)"
        databaseService.fetch(path: buyerPath)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    if let user = FirebaseService.shared.currentUser {
                        if self?.customerName.isEmpty == true {
                            self?.customerName = user.displayName ?? ""
                        }
                        if self?.customerPhone.isEmpty == true {
                            self?.customerPhone = user.phoneNumber ?? ""
                        }
                    }
                }
            } receiveValue: { [weak self] (user: UserModel) in
                guard let self else { return }
                if self.customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.customerName = user.name
                }
                if self.customerPhone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.customerPhone = user.phone
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Selection Helpers

    func selectMenu(_ menu: MenuModel) {
        guard selectedMenuId != menu.id else { return }
        selectedMenuId = menu.id
        selectedCategory = "Todos"
    }

    func itemCount(for category: String) -> Int {
        guard let activeMenu else { return 0 }
        if category == "Todos" {
            return activeMenu.items.count
        }
        return activeMenu.items.filter { $0.category == category }.count
    }

    func selectedCount(in menu: MenuModel) -> Int {
        menu.items.reduce(0) { partial, item in
            guard item.isAvailable else { return partial }
            return partial + (itemQuantities[item.id] ?? 0)
        }
    }

    func quantity(for item: MenuItem) -> Int {
        itemQuantities[item.id] ?? 0
    }

    func incrementQuantity(for item: MenuItem) {
        guard item.isAvailable else { return }
        let current = itemQuantities[item.id] ?? 0
        itemQuantities[item.id] = current + 1
    }

    func decrementQuantity(for item: MenuItem) {
        let current = itemQuantities[item.id] ?? 0
        if current <= 1 {
            itemQuantities.removeValue(forKey: item.id)
        } else {
            itemQuantities[item.id] = current - 1
        }
    }

    func clearSelection() {
        itemQuantities.removeAll()
    }

    // MARK: - Order Creation

    func placeOrder(
        seller: Seller,
        paymentMethod: String,
        notes: String
    ) {
        guard let customerId = FirebaseService.shared.currentUser?.uid else {
            orderErrorMessage = "Você precisa estar autenticado para fazer um pedido."
            showOrderErrorAlert = true
            return
        }

        let orderItems = selectedOrderItems
        guard !orderItems.isEmpty, orderTotal > 0 else {
            orderErrorMessage = "Adicione pelo menos 1 item ao pedido antes de finalizar."
            showOrderErrorAlert = true
            return
        }

        let trimmedName = customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = trimmedName.isEmpty
            ? (FirebaseService.shared.currentUser?.displayName ?? "Cliente")
            : trimmedName
        let resolvedPhone = customerPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let order = OrderModel(
            id: UUID().uuidString,
            sellerId: seller.id,
            sellerName: seller.businessName,
            customerId: customerId,
            customerName: resolvedName,
            customerPhone: resolvedPhone,
            items: orderItems,
            total: orderTotal,
            status: .pending,
            paymentMethod: paymentMethod,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
            createdAt: Date(),
            estimatedDeliveryTime: estimatedPreparationTime
        )

        isSubmittingOrder = true
        let orderPath = "\(Constants.FirebasePaths.orders)/\(order.id)"

        databaseService.save(order, path: orderPath)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSubmittingOrder = false
                if case .failure(let error) = completion {
                    self?.orderErrorMessage = "Não foi possível salvar o pedido: \(error.localizedDescription)"
                    self?.showOrderErrorAlert = true
                }
            } receiveValue: { [weak self] _ in
                guard let self else { return }
                self.lastCreatedOrder = order
                self.itemQuantities.removeAll()
                self.showOrderConfirmationSheet = false
                self.showOrderSuccessAlert = true
                NotificationCenter.default.post(name: .orderCreated, object: order.id)
            }
            .store(in: &cancellables)
    }
}
