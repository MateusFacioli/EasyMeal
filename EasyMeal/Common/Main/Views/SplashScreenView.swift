//  SplashScreenView.swift
//  EasyMeal
// 
//  Created by Mateus Rodrigues on 02/06/26.
//

import SwiftUI

struct SplashScreenView: View {
    @Binding var showSplash: Bool
    @State private var scale = 0.3
    @State private var opacity = 0.0
    @State private var rotation = -180.0
    @State private var plateOffset: CGFloat = -200
    @State private var forkOffset: CGFloat = -300
    @State private var knifeOffset: CGFloat = 300
    @State private var sloganOpacity = 0.0
    @State private var bgGradient = false
    
    var body: some View {
        ZStack {
            // Fundo animado
            LinearGradient(
                gradient: Gradient(colors: bgGradient ?
                    [AppColors.Background.gradientOrange,AppColors.Background.gradientYellow, AppColors.Accent.white] : [AppColors.Accent.white, AppColors.Accent.white, AppColors.Accent.white]
                ),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 2.0), value: bgGradient)
            
            VStack(spacing: 30) {
                // Logo principal com utensílios
                ZStack {
                    // Garfo
                    Image(systemName: AppIcons.Food.forkKnife)
                        .font(.system(size: 50))
                        .foregroundColor(AppColors.Background.gradientOrange)
                        .offset(x: forkOffset)
                        .rotationEffect(.degrees(-45))
                    
                    // Faca
                    Image(systemName: AppIcons.Food.forkKnife)
                        .font(.system(size: 50))
                        .foregroundColor(AppColors.Background.gradientOrange)
                        .offset(x: knifeOffset)
                        .rotationEffect(.degrees(45))
                        .scaleEffect(x: -1, y: 1)
                    
                    // Prato
                    Circle()
                        .stroke(AppColors.Background.gradientOrange, lineWidth: 3)
                        .frame(width: 180, height: 180)
                        .offset(y: plateOffset)
                    
                    // Logo
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .frame(width: 150, height: 150)
                        .shadow(color: AppColors.Background.gradientOrange, radius: 20, y: 10)
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                }
                
                VStack(spacing: 12) {
                    // Título
                    Text("EasyMeal")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.Accent.tertiary)
                        .opacity(opacity)
                    
                    // Slogan
                    Text("Conectando sabores,\n aproximando pessoas")
                        .font(.title3.weight(.medium))
                        .multilineTextAlignment(.center)
                        .foregroundColor(AppColors.Background.gradientOrange)
                        .opacity(sloganOpacity)
                    
                    // Ícone de ponte/conexão
                    HStack(spacing: 8) {
                        Image(systemName: AppIcons.TabBar.profile)
                            .font(.caption)
                        Image(systemName: AppIcons.Misc.arrowLeftRight)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.tertiary)
                        Image(systemName: AppIcons.Business.store)
                            .font(.caption)
                    }
                    .foregroundColor(AppColors.Accent.disabled)
                    .opacity(sloganOpacity)
                    
                    // Loading
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(AppColors.Accent.tertiary)
                        .padding(.top, 10)
                        .opacity(sloganOpacity)
                }
                .opacity(opacity)
            }
        }
        .onAppear {
            // Animação em sequência
            withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) {
                bgGradient = true
                scale = 1.0
                opacity = 1.0
                rotation = 0
                plateOffset = 0
            }
            
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.3)) {
                forkOffset = -45
                knifeOffset = 45
            }
            
            withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
                sloganOpacity = 1.0
            }
            
            // Tempo total: 3 segundos
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.easeOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}

#if DEBUG
struct SplashScreenView_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreenView(showSplash: .constant(true))
    }
}
#endif
