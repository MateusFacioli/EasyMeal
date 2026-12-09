//
//  MainHomeBrandHeader.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct MainHomeBrandHeader: View {
    var body: some View {
        VStack(spacing: 10) {
            Image("Logo")
                .resizable()
                .scaledToFit()
                .clipShape(Circle())
                .frame(width: 160, height: 160)
                .shadow(
                    color: AppColors.Accent.primary.opacity(0.16),
                    radius: 12,
                    y: 8
                )

            Text("EasyMeal")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Conectando comerciantes e clientes")
                .font(.subheadline)
                .foregroundColor(AppColors.Accent.disabled)
        }
        .padding(.top, 50)
    }
}
