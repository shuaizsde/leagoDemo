//
//  File.swift
//  Leago
//
//  Created by Shuai Zhang on 3/24/24.
//

import Foundation
import SwiftUI

class LGOUser: ObservableObject, Observable {
    @Published var name: String
    @Published var isSignedin: Bool

    init(name: String, isSignedin: Bool) {
        self.name = name
        self.isSignedin = isSignedin
    }
}
