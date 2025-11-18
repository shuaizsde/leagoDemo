//
//  AuthenticationService.swift
//  Leago
//
//  Firebase Authentication Service
//

import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import AuthenticationServices
import GoogleSignIn
import CryptoKit

@MainActor
class AuthenticationService: ObservableObject {
    @Published var currentUser: FirebaseAuth.User?
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    // Store current nonce for Apple Sign In
    private var currentNonce: String?
    
    init() {
        // Listen for auth state changes
        auth.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
            }
        }
    }
    
    // MARK: - Email/Password Authentication
    
    func signUp(email: String, password: String, name: String) async throws {
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            
            // Update display name
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = name
            try await changeRequest.commitChanges()
            
            // Save user data to Firestore
            try await saveUserToFirestore(uid: result.user.uid, email: email, name: name)
            
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func signIn(email: String, password: String) async throws {
        do {
            _ = try await auth.signIn(withEmail: email, password: password)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Google Sign In
    
    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AuthError.noClientID
        }
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootViewController = window.rootViewController else {
            throw AuthError.noRootViewController
        }
        
        do {
            let userAuthentication = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
            
            guard let idToken = userAuthentication.user.idToken?.tokenString else {
                throw AuthError.noIDToken
            }
            
            let accessToken = userAuthentication.user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
            
            let result = try await auth.signIn(with: credential)
            
            // Save user data
            try await saveUserToFirestore(
                uid: result.user.uid,
                email: result.user.email ?? "",
                name: result.user.displayName ?? "Google User"
            )
            
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Apple Sign In
    
    // Generate a random nonce for Apple Sign In
    func generateNonce() -> String {
        let nonce = randomNonceString()
        self.currentNonce = nonce
        return sha256(nonce)
    }
    
    func signInWithApple(authorization: ASAuthorization) async throws {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            throw AuthError.invalidCredential
        }
        
        guard let identityToken = appleIDCredential.identityToken,
              let identityTokenString = String(data: identityToken, encoding: .utf8) else {
            throw AuthError.noIDToken
        }
        
        guard let nonce = currentNonce else {
            throw AuthError.noNonce
        }
        
        let credential = OAuthProvider.appleCredential(
            withIDToken: identityTokenString,
            rawNonce: nonce,
            fullName: appleIDCredential.fullName
        )
        
        do {
            let result = try await auth.signIn(with: credential)
            
            // Get user info - use display name from Firebase result
            let displayName = result.user.displayName ?? ""
            
            // Save user data
            try await saveUserToFirestore(
                uid: result.user.uid,
                email: result.user.email ?? appleIDCredential.email ?? "",
                name: displayName.isEmpty ? "Apple User" : displayName
            )
            
            // Clear nonce after use
            currentNonce = nil
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // Helper: Generate random nonce string
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
        }
        
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }
        return String(nonce)
    }
    
    // Helper: SHA256 hash
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()
        
        return hashString
    }
    
    // MARK: - Phone Authentication
    
    func signInWithPhone(phoneNumber: String) async throws -> String {
        do {
            let verificationID = try await PhoneAuthProvider.provider().verifyPhoneNumber(phoneNumber, uiDelegate: nil)
            return verificationID
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func verifyPhoneCode(verificationID: String, code: String) async throws {
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: code
        )
        
        do {
            let result = try await auth.signIn(with: credential)
            
            // Save user data
            try await saveUserToFirestore(
                uid: result.user.uid,
                email: result.user.email ?? "",
                name: result.user.displayName ?? "Phone User"
            )
            
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Password Reset
    
    func resetPassword(email: String) async throws {
        do {
            try await auth.sendPasswordReset(withEmail: email)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Sign Out
    
    func signOut() throws {
        do {
            try auth.signOut()
            GIDSignIn.sharedInstance.signOut()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Firestore Helper
    
    private func saveUserToFirestore(uid: String, email: String, name: String) async throws {
        let userData: [String: Any] = [
            "uid": uid,
            "email": email,
            "displayName": name,
            "createdAt": Timestamp(date: Date()),
            "lastLoginAt": Timestamp(date: Date())
        ]
        
        try await db.collection("users").document(uid).setData(userData, merge: true)
    }
}

// MARK: - Custom Errors

enum AuthError: LocalizedError {
    case noClientID
    case noRootViewController
    case noIDToken
    case invalidCredential
    case noNonce
    
    var errorDescription: String? {
        switch self {
        case .noClientID:
            return "No client ID found"
        case .noRootViewController:
            return "No root view controller found"
        case .noIDToken:
            return "No ID token found"
        case .invalidCredential:
            return "Invalid credential"
        case .noNonce:
            return "No nonce found"
        }
    }
}

