//
//  BuyerProfileContent.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct BuyerProfileContent: View {
    let user: UserModel
    let totalOrders: Int
    let totalFavorites: Int
    let totalRatings: Int
    let searchRadius: Double
    let notificationsEnabled: Bool
    let preferredPayment: String?
    let recentOrders: [OrderModel]
    @Binding var selectedImage: UIImage?
    let isUploadingImage: Bool
    let onCameraTap: () -> Void
    let onEditProfile: () -> Void
    let onLogout: () -> Void
    let onDeleteAccount: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ProfileHeaderSection(
                user: user,
                selectedImage: $selectedImage,
                isUploadingImage: isUploadingImage,
                onCameraTap: onCameraTap
            )

            ProfileStatisticsSection(
                totalOrders: totalOrders,
                totalFavorites: totalFavorites,
                totalRatings: totalRatings
            )

            ProfilePersonalInfoSection(user: user)

            ProfilePreferencesSection(
                searchRadius: searchRadius,
                notificationsEnabled: notificationsEnabled,
                preferredPayment: preferredPayment,
                onTap: onEditProfile
            )

            if !recentOrders.isEmpty {
                ProfileRecentOrdersSection(orders: recentOrders)
            }

            ProfileAccountActionsSection(
                onEditProfile: onEditProfile,
                onLogout: onLogout,
                onDeleteAccount: onDeleteAccount
            )

            ProfileFooterView()
        }
    }
}
