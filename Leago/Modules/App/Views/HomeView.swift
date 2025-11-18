//
//  HomeView.swift
//  Leago
//
//  Created by Shuai Zhang on 3/19/24.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var currentUser: LGOUser
    @EnvironmentObject var authService: AuthenticationService

    var body: some View {
        TabView {
            LGOServicesRootView()
                .environmentObject(authService)
                .tabItem {
                    Image(systemName: "house")
                    Text("Services")
                }

            NavigationView {
                LGOChatView()
            }
            .tabItem {
                Image(systemName: "text.bubble")
                Text("AI Copilot")
            }

            LGOProfileRootView()
                .environmentObject(authService)
                .tabItem {
                    Image(systemName: "person.crop.circle")
                    Text("About")
                }
        }
    }

}

#Preview {
    HomeView()
}
