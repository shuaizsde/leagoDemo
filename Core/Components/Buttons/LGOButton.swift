//
//  DDGButton.swift
//  DubDubGrub
//
//  Created by Simon Zhang on 9/21/23.
//

import SwiftUI

struct LGOButton: View {
    var primaryColor = Color.brandPrimary
    var isReversedColor = false
    var title: String

    var body: some View {
        if !isReversedColor {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(primaryColor)
                .foregroundColor(.white)
                .cornerRadius(8)
        } else {
            Text(title)
               .frame(maxWidth: .infinity, minHeight: 56) // Ensure it tries to expand
               .background(RoundedRectangle(cornerRadius: 8)
                   .stroke(primaryColor, lineWidth: 1))
               .foregroundColor(primaryColor)
        }
    }
}

struct DDGButton_Previews: PreviewProvider {
    static var previews: some View {
        LGOButton(title: "Test Button")
    }
}
