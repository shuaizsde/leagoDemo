//
//  LGOServicesHomeView.swift
//  Leago
//
//  Created by Shuai Zhang on 3/23/24.
//

import SwiftUI
struct LGOServicesRootView: View {
    @EnvironmentObject var authService: AuthenticationService
    
    var userName: String {
        if let displayName = authService.currentUser?.displayName, !displayName.isEmpty {
            return displayName
        } else if let email = authService.currentUser?.email {
            return email.components(separatedBy: "@").first ?? "User"
        } else {
            return "User"
        }
    }
    
    var body: some View {
        NavigationView {
            ServiceHomeView()
                .navigationTitle("Hello, \(userName)")
        }
    }
}

struct ServiceHomeView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                LGOCardView(
                    iconImage: Image("calculator_green"),
                    title: "NIW/EB1-A Eligibility Assessment",
                    subtitle: "Try Leago AI's free assessment tool to learn your eligibility."
                )

                NavigationLink(destination: LGOQuestionSectionView()) {
                    LGOCardView(
                        iconImage: Image("stamp_blue"),
                        title: "NIW application",
                        subtitle: "Leago AI guides your NIW application step by step."
                    )
                }
                LGOCardView(
                    iconImage: Image("stamp_blue"),
                    title: "NIW application",
                    subtitle: "Leago AI guides your NIW application step by step."
                )
                LGOCardView(
                    iconImage: Image("stamp_purple"),
                    title: "EB1-A application",
                    subtitle: "Leago AI guides your NIW application step by step."
                )

                HStack(spacing: 8) {
                    LGOCardView(
                        iconImage: Image("calendar_water_blue"),
                        title: "Visa Bulletin",
                        subtitle: "Check visa availability and processing time"
                    )

                    LGOCardView(
                        iconImage: Image("search_yellow"),
                        title: "Ask AI Copilot",
                        subtitle: "Get instant answers for your questions."
                    )
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    LGOServicesRootView()
}
