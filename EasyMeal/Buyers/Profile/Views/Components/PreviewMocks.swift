//
//  PreviewMocks.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 26/06/26.
//
 //MARK: fix: MATT REMOVER
import Foundation
import SwiftUI

#if DEBUG

// MARK: - AuthViewModel Mock
extension AuthViewModel {
    static var preview: AuthViewModel {
        let vm = AuthViewModel()
        vm.currentUser = UserModel.preview
        vm.isAuthenticated = true
        vm.isLoading = false
        return vm
    }
    
    static var previewLoading: AuthViewModel {
        let vm = AuthViewModel()
        vm.isAuthenticated = true
        vm.isLoading = true
        return vm
    }
    
    static var previewError: AuthViewModel {
        let vm = AuthViewModel()
        vm.isAuthenticated = true
        vm.isLoading = false
        vm.errorMessage = "Erro ao carregar perfil"
        return vm
    }
    
    static var previewNotAuthenticated: AuthViewModel {
        let vm = AuthViewModel()
        vm.isAuthenticated = false
        vm.isLoading = false
        return vm
    }
}

// MARK: - UserModel Mock
extension UserModel {
    static var preview: UserModel {
        UserModel(
            id: "preview123",
            email: "maria@email.com",
            name: "Maria Silva",
            cpf_cnpj: "12345678900",
            phone: "11999998888",
            address: "Rua das Flores, 123 - São Paulo",
            userType: .buyer,
            isPhoneVerified: true,
            profileImageURL: nil,
            createdAt: Date().addingTimeInterval(-90 * 24 * 3600),
            fcmToken: nil
        )
    }
    
    static var previewSeller: UserModel {
        UserModel(
            id: "seller123",
            email: "joao@email.com",
            name: "João Comerciante",
            cpf_cnpj: "12345678000190",
            phone: "11988887777",
            address: "Av. Principal, 500 - São Paulo",
            userType: .seller,
            isPhoneVerified: true,
            profileImageURL: nil,
            createdAt: Date().addingTimeInterval(-180 * 24 * 3600),
            fcmToken: nil
        )
    }
}

// MARK: - Buyer Mock
extension Buyer {
    static var preview: Buyer {
        Buyer(
            id: "preview123",
            userId: "preview123",
            favoriteSellerIds: ["seller1", "seller2"],
            searchRadius: 1000,
            notificationPreferences: NotificationPreferences.preview,
            profileImageURL: nil
        )
    }
}

// MARK: - NotificationPreferences Mock
extension NotificationPreferences {
    static var preview: NotificationPreferences {
        NotificationPreferences(
            favoriteSellerOnline: true,
            newOffersNearby: true,
            orderUpdates: true,
            promotions: false
        )
    }
}

// MARK: - Seller Mock
extension Seller {
    static var preview: Seller {
        Seller(
            id: "seller1",
            userId: "seller1",
            businessName: "Lanches do Zé",
            description: "Melhores lanches da região",
            isOnline: true,
            distance: 1.5,
            currentLocation: Location(latitude: -23.5505, longitude: -46.6333),
            schedules: [],
            menuId: nil,
            rating: 4.5,
            totalReviews: 42,
            isAvailableNow: true,
            profileImageURL: nil
        )
    }
}

// MARK: - OrderModel Mock
extension OrderModel {
    static var previews: [OrderModel] {
        [
            OrderModel(
                id: "ORD001",
                sellerId: "S1",
                sellerName: "Lanches do Zé",
                customerId: "preview123",
                customerName: "Maria Silva",
                customerPhone: "11999998888",
                items: [],
                total: 35.90,
                status: .delivered,
                paymentMethod: "PIX",
                notes: "Sem cebola",
                createdAt: Date().addingTimeInterval(-86400),
                estimatedDeliveryTime: 30
            ),
            OrderModel(
                id: "ORD002",
                sellerId: "S2",
                sellerName: "Doces da Ana",
                customerId: "preview123",
                customerName: "Maria Silva",
                customerPhone: "11999998888",
                items: [],
                total: 22.50,
                status: .preparing,
                paymentMethod: "Cartão",
                notes: nil,
                createdAt: Date().addingTimeInterval(-3600),
                estimatedDeliveryTime: 25
            ),
            OrderModel(
                id: "ORD003",
                sellerId: "S3",
                sellerName: "Sucos Naturais",
                customerId: "preview123",
                customerName: "Maria Silva",
                customerPhone: "11999998888",
                items: [],
                total: 15.00,
                status: .confirmed,
                paymentMethod: "PIX",
                notes: nil,
                createdAt: Date().addingTimeInterval(-7200),
                estimatedDeliveryTime: 20
            )
        ]
    }
}

// MARK: - BuyerProfileViewModel Mock
extension BuyerProfileViewModel {
    static var preview: BuyerProfileViewModel {
        let vm = BuyerProfileViewModel()
        vm.state = .loaded(.preview)
        vm.buyer = .preview
        vm.totalOrders = 12
        vm.totalFavorites = 5
        vm.totalRatings = 3
        vm.searchRadius = 1000
        vm.notificationsEnabled = true
        vm.preferredPayment = "PIX"
        vm.recentOrders = OrderModel.previews
        vm.isLoading = false
        return vm
    }
    
    static var previewLoading: BuyerProfileViewModel {
        let vm = BuyerProfileViewModel()
        vm.state = .loading
        vm.isLoading = true
        return vm
    }
    
    static var previewError: BuyerProfileViewModel {
        let vm = BuyerProfileViewModel()
        vm.state = .error("Erro ao carregar perfil")
        vm.errorMessage = "Erro ao carregar perfil"
        vm.isLoading = false
        return vm
    }
}

#endif
