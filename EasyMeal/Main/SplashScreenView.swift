//  SplashScreenView.swift
//  EasyMeal
// 
//  Created by Mateus Rodrigues on 02/06/26.
//

import SwiftUI

struct SplashScreenView: View {
    // Controls when to finish splash
    @Binding var isActive: Bool

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .clipShape(Circle())
                    .frame(width: 160, height: 160)
                    .shadow(color: Color.accentColor.opacity(0.16), radius: 12, y: 8)

                Text("Conectando comerciantes e clientes")
                    .font(.title3.weight(.medium))
                    .foregroundColor(.accentColor)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                isActive = false
            }
        }
    }
}

#if DEBUG
#Preview {
    SplashScreenView(isActive: .constant(true))
}
#endif
