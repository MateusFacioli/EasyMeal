//
//  EasyMealApp.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 06/02/26.
//

import SwiftUI
import FirebaseCore
import FirebaseDatabase

@main
struct EasyMealApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var authViewModel = AuthViewModel()
    @State private var showSplash = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashScreenView(showSplash: $showSplash)
                        .transition(.opacity)
                } else {
                    ContentView()
                        .environmentObject(authViewModel)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showSplash)
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Configurar Firebase (apenas configure, sem setPersistenceEnabled)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("✅ Firebase configurado com sucesso!")
        }
        
        return true
    }
}
