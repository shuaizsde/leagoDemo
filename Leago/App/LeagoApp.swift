//
//  LeagoApp.swift
//  Leago
//
//  Created by Shuai Zhang on 3/19/24.
//

import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct LeagoApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject var authService = AuthenticationService()
    
    init() {
        // Configure Firebase
        FirebaseApp.configure()
        
        // Verify Firebase is configured
        if let app = FirebaseApp.app() {
            print("✅ Firebase initialized successfully")
            print("📱 App name: \(app.name)")
            print("🔑 Project ID: \(app.options.projectID ?? "Unknown")")
        } else {
            print("❌ Firebase initialization failed!")
        }
    }

    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                HomeView()
                    .environmentObject(authService)
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                LGOSignInSignUpView()
                    .environmentObject(authService)
            }
        }
    }
}
