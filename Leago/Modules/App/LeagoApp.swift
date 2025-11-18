//
//  LeagoApp.swift
//  Leago
//
//  Created by Shuai Zhang on 3/19/24.
//

import SwiftUI

@main
struct LeagoApp: App {
    // test
    let persistenceController = PersistenceController.shared
    @StateObject var currentUser = LGOUser(name: "Simon", isSignedin: false)

    var body: some Scene {
        WindowGroup {
            if currentUser.isSignedin {
                HomeView()
                    .environmentObject(currentUser)
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                LGOSignInSignUpView()
                    .environmentObject(currentUser)
            }
        }
    }
}
