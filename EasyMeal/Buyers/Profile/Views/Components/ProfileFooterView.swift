//
//  ProfileFooterView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfileFooterView: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("EasyMeal v1.0.0")
                .font(.caption2)
                .foregroundColor(.appTextSecondary)
            Text("Conectando comerciantes e clientes")
                .font(.caption2)
                .foregroundColor(.appTextSecondary)
        }
        .padding(.top, 30)
        .padding(.bottom, 40)
    }
}
