//
//  SellerProfileContent.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerProfileContent: View {
    @ObservedObject var viewModel: SellerProfileViewModel
    let onEditProfile: () -> Void
    let onLocationSetup: () -> Void
    let onScheduleSetup: () -> Void
    let onLogout: () -> Void
    let onDeleteAccount: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            SellerProfileHeaderSection(
                seller: viewModel.seller,
                user: viewModel.user,
                isOnline: viewModel.isOnline,
                isUpdating: viewModel.isUpdatingOnlineStatus,
                onEditTap: onEditProfile,
                onOnlineToggle: viewModel.updateOnlineStatus
            )

            SellerStatisticsSection(
                totalSales: viewModel.totalSales,
                totalReviews: viewModel.seller?.totalReviews ?? 0,
                totalCustomers: viewModel.totalCustomers
            )

            SellerInfoSection(
                seller: viewModel.seller,
                onEditProfile: onEditProfile,
                onLocationSetup: onLocationSetup,
                onScheduleSetup: onScheduleSetup
            )

            SellerSettingsSection(onEditProfile: onEditProfile)

            SellerAccountActionsSection(
                onLogout: onLogout,
                onDeleteAccount: onDeleteAccount
            )

            ProfileFooterView()
        }
    }
}
