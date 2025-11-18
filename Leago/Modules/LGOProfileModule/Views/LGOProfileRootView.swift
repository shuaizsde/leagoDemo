//
//  LGOProfileRootView.swift
//  Leago
//
//  Created by Shuai Zhang on 3/23/24.
//

import SwiftUI

struct LGOProfileRootView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State var showSheet: Bool = false
    @State private var showingSignOutAlert = false

    init() {
        UITableView.appearance().backgroundColor = .clear
    }

    var body: some View {
        NavigationView {
            List {
                // My Profile
                Section {
                    LGOProfileViewNameCell(authService: authService)
                    Button(action: {
                        showSheet.toggle()
                    }, label: {
                        LGOInviteFriendCell()

                    })
                    .listRowBackground(
                        RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                            .fill(Color.accentColor.opacity(0.2))
                            .padding(.vertical, 5)
                    )
                } header: {
                    Text("My Profile").font(.title3).bold()
                }
                .listRowInsets(EdgeInsets())
                .textCase(nil)

                // My Cases
                Section {
                    LGOProfileViewBaseCell(
                        image: Image("folder_icon_small"),
                        title: "Cases",
                        detailView: LGOCasesListView()
                    )
                    LGOProfileViewBaseCell(
                        image: Image("calculator_icon_small"),
                        title: "Eligibility assessments",
                        detailView: LGOEligibilityAssetsListView()
                    )
                } header: {
                    Text("My cases").font(.title3).bold()
                }
                .listRowInsets(.init(top: 0, leading: 0, bottom: 0, trailing: 20))
                .textCase(nil)

                // Others
                Section {
                    LGOProfileViewBaseCell(
                        image: Image("settings_icon_small"),
                        title: "Settings",
                        detailView: LGOSettingsListView()
                    )
                    LGOProfileViewBaseCell(
                        image: Image("question_icon_small"),
                        title: "Help Center",
                        detailView: LGOHelpCenterListView()
                    )
                    LGOProfileViewBaseCell(
                        image: Image("shield_icon_small"),
                        title: "Policy",
                        detailView: LGOPolicyListView()
                    )
                    
                    // Sign Out Button
                    Button(action: {
                        showingSignOutAlert = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square")
                                .foregroundColor(.red)
                                .padding(.trailing, 8)
                            Text("Sign Out")
                                .foregroundColor(.red)
                        }
                        .padding()
                    }
                    .listRowBackground(
                        RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                            .fill(Color.defaultCellAccent)
                            .padding(.vertical, 5)
                    )
                    .listRowSeparator(.hidden)
                } header: {
                    Text("Others").font(.title3).bold()
                }
                .listRowInsets(.init(top: 0, leading: 0, bottom: 0, trailing: 20))
                .textCase(nil)
            }
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 64)
            .navigationTitle("About")
            // .environment(\.defaultMinListHeaderHeight, 45)
            // .listRowInsets(.init(top: 50, leading: 40, bottom: 0, trailing: 40))
        }
        .sheet(isPresented: $showSheet, content: {
            OnlineBottomSheet()
        })
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                do {
                    try authService.signOut()
                } catch {
                    print("Error signing out: \(error.localizedDescription)")
                }
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
}

struct SecondScreen: View {

    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.red
                .edgesIgnoringSafeArea(.all)

            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }, label: {
                Image(systemName: "xmark")
                    .foregroundColor(.white)
                    .font(.largeTitle)
                    .padding(20)
            })
        }
    }
}

// Define the view for the name cell
struct LGOProfileViewNameCell: View {
    @ObservedObject var authService: AuthenticationService
    
    var body: some View {
        HStack {
            // User profile image
            if let photoURL = authService.currentUser?.photoURL {
                AsyncImage(url: photoURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundColor(.gray)
                }
                .frame(width: 62, height: 62)
                .clipShape(Circle())
                .padding(.trailing, 8)
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 62, height: 62)
                    .foregroundColor(.gray)
                    .padding(.trailing, 8)
            }

            VStack(alignment: .leading) {
                Text(authService.currentUser?.displayName ?? "User")
                    .font(.title2).bold()
                Text(authService.currentUser?.email ?? "No email")
                    .font(.headline)
            }
            .foregroundColor(.gray)
        }
        .padding()
        .listRowSeparator(.hidden)
        .listRowBackground(
            RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                .fill(Color.defaultCellAccent)
                .padding(.vertical, 5)
        )
    }
}

struct LGOInviteFriendCell: View {
    var body: some View {
        HStack {
            Image("invite_friend_icon_small")
                .padding(.trailing, 8)
            Text("Invite a friend")
            Spacer()
            Text("Get link")
        }
        .padding()
    }
}

struct LGOProfileViewBaseCell<DetailView: View>: View {
    var image: Image
    var title: String
    var detailView: DetailView

    var body: some View {
        NavigationLink(destination: detailView) {
            HStack {
                image.padding(.trailing, 8)
                Text(title)
            }
            .padding()

        }
        .listRowBackground(
            RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                .fill(Color.defaultCellAccent)
                .padding(.vertical, 5)
        )
        .listRowSeparator(.hidden)
    }
}

struct LGOProfileRootView_Previews: PreviewProvider {
    static var previews: some View {
        LGOProfileRootView()
    }
}
