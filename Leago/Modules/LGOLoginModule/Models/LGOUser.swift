//
//  LGOUser.swift
//  Leago
//
//  Created by Shuai Zhang on 3/24/24.
//  Updated for Firebase integration
//

import Foundation
import SwiftUI
import FirebaseAuth

class LGOUser: ObservableObject, Observable {
    @Published var uid: String?
    @Published var name: String
    @Published var email: String?
    @Published var photoURL: URL?
    @Published var isSignedin: Bool
    @Published var phoneNumber: String?
    @Published var createdAt: Date?
    
    init(
        uid: String? = nil,
        name: String,
        email: String? = nil,
        photoURL: URL? = nil,
        isSignedin: Bool,
        phoneNumber: String? = nil,
        createdAt: Date? = nil
    ) {
        self.uid = uid
        self.name = name
        self.email = email
        self.photoURL = photoURL
        self.isSignedin = isSignedin
        self.phoneNumber = phoneNumber
        self.createdAt = createdAt
    }
    
    // Update from Firebase User
    func updateFromFirebaseUser(_ firebaseUser: User?) {
        if let user = firebaseUser {
            self.uid = user.uid
            self.name = user.displayName ?? "User"
            self.email = user.email
            self.photoURL = user.photoURL
            self.phoneNumber = user.phoneNumber
            self.isSignedin = true
        } else {
            self.uid = nil
            self.name = "Guest"
            self.email = nil
            self.photoURL = nil
            self.phoneNumber = nil
            self.isSignedin = false
        }
    }
    
    // Convert to dictionary for Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "name": name,
            "isSignedin": isSignedin
        ]
        
        if let uid = uid { dict["uid"] = uid }
        if let email = email { dict["email"] = email }
        if let photoURL = photoURL { dict["photoURL"] = photoURL.absoluteString }
        if let phoneNumber = phoneNumber { dict["phoneNumber"] = phoneNumber }
        if let createdAt = createdAt { dict["createdAt"] = createdAt }
        
        return dict
    }
}
