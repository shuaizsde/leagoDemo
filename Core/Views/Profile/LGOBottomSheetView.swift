// swiftlint:disable line_length
//
//  LGOBottomSheetView.swift
//
//  Created by Shuai Zhang on 3/23/24.
//

import SwiftUI

enum BottomSheetType: Int {
    case online = 0
    case offline

    func view() -> AnyView {
        switch self {
        case .online:
            return AnyView(OnlineBottomSheet())
        case .offline:
            return AnyView(OfflineBottomSheet())
        }
    }
}

struct BottomSheet: View {

    @Binding var isShowing: Bool
    var content: AnyView

    var body: some View {
        ZStack(alignment: .bottom) {
            if isShowing {
                Color.black
                    .opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        isShowing.toggle()
                    }
                content
                    .padding(.bottom, 42)
                    .transition(.move(edge: .bottom))
                    .background(
                        Color(uiColor: .white)
                    )
                    .cornerRadius(16, corners: [.topLeft, .topRight])
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
        .animation(.easeInOut, value: isShowing)
    }
}

struct ButtonLarge: View {

    var label: String
    var background: Color = .white
    var textColor: Color = .black.opacity(0.9)
    var action: (() -> Void)

    let cornorRadius: CGFloat = 8

    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                Text(label)
                    .foregroundColor(textColor)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(1)
            }
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: cornorRadius)
                    .stroke(.gray.opacity(0.5), lineWidth: 1)
            )
        }
        .background(background)
        .cornerRadius(cornorRadius)
    }
}
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorners(radius: radius, corners: corners) )
    }
}

struct RoundedCorners: Shape {

    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct OnlineBottomSheet: View {

    let buttonHeight: CGFloat = 55

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Go Online")
                    .foregroundColor(.black.opacity(0.9))
                    .font(.system(size: 20, weight: .bold))

                Spacer()
            }
            .padding(.top, 16)
            .padding(.bottom, 4)

            Text("Are you want to go online? If yes then you can go online or also you can snooz availability or stay offline if not.")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black.opacity(0.7))
                .padding(.bottom, 24)

            ButtonLarge(label: "Snooz Availability", action: {
                // Action will be here
            })
            .frame(height: buttonHeight)

            ButtonLarge(label: "Go Online", action: {
                // Action will be here
            })
            .frame(height: buttonHeight)
            .padding(.vertical, 2)

            ButtonLarge(label: "Stay Offline", background: .pink.opacity(0.95), textColor: .white, action: {
                // Action will be here
            })
            .frame(height: buttonHeight)
        }
        .padding(.horizontal, 16)
    }
}
struct OfflineBottomSheet: View {

    let buttonHeight: CGFloat = 55

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Go Online")
                    .foregroundColor(.black.opacity(0.9))
                    .font(.system(size: 20, weight: .bold))

                Spacer()
            }
            .padding(.top, 16)
            .padding(.bottom, 4)

            Text("Are you want to go offline? If yes then you can go offline or also you can snooz availability or stay online if not.")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black.opacity(0.7))
                .padding(.bottom, 24)

            ButtonLarge(label: "Snooz Availability", background: .pink.opacity(0.95), textColor: .white, action: {
                // Action will be here
            })
            .frame(height: buttonHeight)

            ButtonLarge(label: "Go Offline", background: .gray.opacity(0.5), textColor: .white, action: {
                // Action will be here
            })
            .frame(height: buttonHeight)
            .padding(.vertical, 2)

            ButtonLarge(label: "Stay Online", background: .orange.opacity(0.9), textColor: .white, action: {
                // Action will be here
            })
            .frame(height: buttonHeight)
        }
        .padding(.horizontal, 16)
    }
}
// swiftlint:enable line_length
