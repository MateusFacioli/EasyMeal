//
//  ProfileStatisticsSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//
//MARK: MATT REMOVER
import SwiftUI

struct ProfileStatisticsSection: View {
    let totalOrders: Int
    let totalFavorites: Int
    let totalRatings: Int
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                StatCard(
                    title: "Pedidos",
                    value: "\(totalOrders)",
                    icon: AppIcons.Food.bag,
                    color: .appAccent
                )
                
                Divider()
                    .frame(height: 50)
                
                StatCard(
                    title: "Favoritos",
                    value: "\(totalFavorites)",
                    icon: AppIcons.TabBar.favorites,
                    color: .appDanger
                )
                
                Divider()
                    .frame(height: 50)
                
                StatCard(
                    title: "Avaliações",
                    value: "\(totalRatings)",
                    icon: AppIcons.Food.star,
                    color: .appWarning
                )
            }
            .padding(.vertical, 16)
            .background(Color.appCardBackground)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
            .padding(.horizontal)
            .padding(.top, -10)
        }
    }
}

// MARK: - Preview
struct ProfileStatisticsSection_Previews: PreviewProvider {
    static var previews: some View {
        ProfileStatisticsSection(
            totalOrders: 12,
            totalFavorites: 5,
            totalRatings: 3
        )
        .padding()
        .background(Color.appBackground)
    }
}
