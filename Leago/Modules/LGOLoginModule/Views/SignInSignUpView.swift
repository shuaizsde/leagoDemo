//
//  SignInSignUpView.swift
//  Leago
//
//  Created by Shuai Zhang on 3/24/24.
//

import SwiftUI

struct LGOSignInSignUpView: View {
    @State private var showingHomeView = false
    // @EnvironmentObject var currentUser: LGOUser
    @Environment(\.viewController) private var viewControllerHolder: UIViewController?

    var body: some View {
        NavigationView {
            VStack {
                // ImageCollection.signinlogo
                Image("logo_for_sign_in")
                    .padding(.top, 48)

                Text("Welcome to Leago AI")
                    .font(.system(size: 28))
                    .bold()

                Spacer()
                    .frame(height: 12)
                Text("Make legal services accessible to everyone")
                    .font(.system(size: 16))

                Spacer()
                    .frame(height: 96)

                Button( action: {
                   // currentUser.isSignedin = true
                    self.viewControllerHolder?.present(style: .overFullScreen) {
                        HomeView()
                    }
                }, label: {
                    LGOButton(title: "Sign in")
                        .padding(.bottom, 12)
                })

                LGOButton(
                    isReversedColor: true,
                    title: "Create a new account"
                )
                Spacer()
            }.padding()
        }
    }
}
