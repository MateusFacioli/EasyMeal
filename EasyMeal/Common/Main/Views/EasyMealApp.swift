//
//  EasyMealApp.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 06/02/26.
//

import SwiftUI
import FirebaseCore
import FirebaseDatabase
import GoogleSignIn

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
        
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("✅ Firebase configurado com sucesso!")
        }
        
        // Configurar Google Sign-In (ADICIONE)
        GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
            if let error = error {
                print("⚠️ Google Sign-In restore error: \(error.localizedDescription)")
            } else if let user = user {
                print("✅ Google Sign-In restored: \(user.userID ?? "")")
            }
        }
        
        return true
    }
    
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }
}
