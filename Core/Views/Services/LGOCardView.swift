//
//  LGOCardView.swift
//  Leago
//
//  Created by Shuai Zhang on 3/24/24.
//

import SwiftUI


struct LGOCardView: View {
    var iconImage: Image
    var title: String
    var subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            iconImage
               .resizable()
               .frame(width: 36, height: 36) // Icon size

            Text(title)
                .font(.headline)
                .foregroundColor(.black)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.gray)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: 180, alignment: .leading)
        .background(.defaultCellAccent)
        .cornerRadius(10)
    }
}

#Preview {
    LGOCardView(
        iconImage: Image("calculator_green"),
        title: "test",
        subtitle: "another test"
    )
}
