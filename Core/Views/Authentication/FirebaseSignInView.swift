//
//  FirebaseSignInView.swift
//  Leago
//
//  Complete authentication view with all sign-in methods
//

import SwiftUI
import AuthenticationServices

struct FirebaseSignInView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    @State private var isSignUp = false
    @State private var showingAlert = false
    @State private var phoneNumber = ""
    @State private var verificationCode = ""
    @State private var verificationID: String?
    @State private var showPhoneVerification = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Logo
                Image("logo_for_sign_in")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .padding(.top, 60)
                
                Text(isSignUp ? "Create Account" : "Welcome Back")
                    .font(.system(size: 32, weight: .bold))
                
                // Email/Password Form
                VStack(spacing: 16) {
                    if isSignUp {
                        TextField("Name", text: $name)
                            .textFieldStyle(RoundedTextFieldStyle())
                            .textContentType(.name)
                    }
                    
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedTextFieldStyle())
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedTextFieldStyle())
                        .textContentType(isSignUp ? .newPassword : .password)
                    
                    Button(action: handleEmailAuth) {
                        Text(isSignUp ? "Sign Up" : "Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .disabled(email.isEmpty || password.isEmpty || (isSignUp && name.isEmpty))
                }
                .padding(.horizontal, 24)
                
                // Toggle Sign In/Up
                Button(action: { isSignUp.toggle() }) {
                    Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                
                // Divider
                HStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                    Text("OR")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.horizontal, 24)
                
                // Social Sign In Buttons
                VStack(spacing: 12) {
                    // Google Sign In
                    Button(action: handleGoogleSignIn) {
                        HStack {
                            Image(systemName: "g.circle.fill")
                                .font(.title2)
                            Text("Continue with Google")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    
                    // Apple Sign In
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                        request.nonce = authService.generateNonce()
                    } onCompletion: { result in
                        handleAppleSignIn(result: result)
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .cornerRadius(12)
                    
                    // Phone Sign In
                    Button(action: { showPhoneVerification = true }) {
                        HStack {
                            Image(systemName: "phone.fill")
                                .font(.title2)
                            Text("Continue with Phone")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .alert("Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authService.errorMessage ?? "An error occurred")
        }
        .sheet(isPresented: $showPhoneVerification) {
            PhoneVerificationView(
                phoneNumber: $phoneNumber,
                verificationCode: $verificationCode,
                verificationID: $verificationID,
                authService: authService
            )
        }
        .onChange(of: authService.errorMessage) { error in
            if error != nil {
                showingAlert = true
            }
        }
    }
    
    // MARK: - Actions
    
    private func handleEmailAuth() {
        Task {
            do {
                if isSignUp {
                    try await authService.signUp(email: email, password: password, name: name)
                } else {
                    try await authService.signIn(email: email, password: password)
                }
            } catch {
                print("Auth error: \(error.localizedDescription)")
            }
        }
    }
    
    private func handleGoogleSignIn() {
        Task {
            do {
                try await authService.signInWithGoogle()
            } catch {
                print("Google sign in error: \(error.localizedDescription)")
            }
        }
    }
    
    private func handleAppleSignIn(result: Swift.Result<ASAuthorization, Error>) {
        Task {
            switch result {
            case .success(let authorization):
                do {
                    try await authService.signInWithApple(authorization: authorization)
                } catch {
                    print("Apple sign in error: \(error.localizedDescription)")
                }
            case .failure(let error):
                print("Apple sign in failed: \(error.localizedDescription)")
                authService.errorMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - Custom Text Field Style

struct RoundedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
    }
}

// MARK: - Phone Verification Sheet

struct PhoneVerificationView: View {
    @Binding var phoneNumber: String
    @Binding var verificationCode: String
    @Binding var verificationID: String?
    @ObservedObject var authService: AuthenticationService
    @Environment(\.dismiss) var dismiss
    @State private var isCodeSent = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                if !isCodeSent {
                    // Phone Number Input
                    VStack(spacing: 16) {
                        Text("Enter your phone number")
                            .font(.title2)
                            .bold()
                        
                        TextField("+1 (555) 123-4567", text: $phoneNumber)
                            .textFieldStyle(RoundedTextFieldStyle())
                            .keyboardType(.phonePad)
                            .padding(.horizontal)
                        
                        Button(action: sendVerificationCode) {
                            Text("Send Code")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                        .disabled(phoneNumber.isEmpty)
                        .padding(.horizontal)
                    }
                } else {
                    // Verification Code Input
                    VStack(spacing: 16) {
                        Text("Enter verification code")
                            .font(.title2)
                            .bold()
                        
                        Text("Code sent to \(phoneNumber)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        TextField("123456", text: $verificationCode)
                            .textFieldStyle(RoundedTextFieldStyle())
                            .keyboardType(.numberPad)
                            .padding(.horizontal)
                        
                        Button(action: verifyCode) {
                            Text("Verify")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                        .disabled(verificationCode.isEmpty)
                        .padding(.horizontal)
                        
                        Button("Resend Code") {
                            sendVerificationCode()
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                Spacer()
            }
            .padding(.top, 40)
            .navigationBarItems(trailing: Button("Cancel") {
                dismiss()
            })
        }
    }
    
    private func sendVerificationCode() {
        Task {
            do {
                verificationID = try await authService.signInWithPhone(phoneNumber: phoneNumber)
                isCodeSent = true
            } catch {
                print("Error sending code: \(error.localizedDescription)")
            }
        }
    }
    
    private func verifyCode() {
        guard let verificationID = verificationID else { return }
        
        Task {
            do {
                try await authService.verifyPhoneCode(verificationID: verificationID, code: verificationCode)
                dismiss()
            } catch {
                print("Error verifying code: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    FirebaseSignInView()
        .environmentObject(AuthenticationService())
}

