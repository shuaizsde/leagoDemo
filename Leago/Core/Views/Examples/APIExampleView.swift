//
//  APIExampleView.swift
//  Leago
//
//  API调用示例
//

import SwiftUI
import FirebaseAuth

struct APIExampleView: View {
    @StateObject private var apiService = APIService.shared
    @State private var userProfile: UserProfile?
    @State private var assessments: [Assessment] = []
    @State private var cases: [CaseItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // User Profile Section
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("User Profile")
                                .font(.headline)
                            
                            if let profile = userProfile {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Name: \(profile.displayName)")
                                    Text("Email: \(profile.email)")
                                }
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            Button("Load Profile") {
                                Task {
                                    await loadUserProfile()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    
                    // Assessments Section
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Assessments")
                                .font(.headline)
                            
                            ForEach(assessments) { assessment in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(assessment.title)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text(assessment.description)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            Button("Load Assessments") {
                                Task {
                                    await loadAssessments()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    
                    // Cases Section
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Cases")
                                .font(.headline)
                            
                            ForEach(cases) { caseItem in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(caseItem.title)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Text(caseItem.status.displayName)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    Text(caseItem.priority.displayName)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(priorityColor(caseItem.priority))
                                        .cornerRadius(4)
                                }
                                .padding()
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            HStack(spacing: 12) {
                                Button("Load Cases") {
                                    Task {
                                        await loadCases()
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                
                                Button("Create Test Case") {
                                    Task {
                                        await createTestCase()
                                    }
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    
                    // Error Message
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("API Examples")
            .overlay {
                if isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
        }
    }
    
    // MARK: - API Calls
    
    private func loadUserProfile() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 使用当前用户ID
            guard let userId = apiService.getCurrentUserId() else {
                errorMessage = "No user logged in"
                return
            }
            
            userProfile = try await apiService.getUserProfile(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
            apiService.handleError(error)
        }
        
        isLoading = false
    }
    
    private func loadAssessments() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response: PaginatedResponse<Assessment> = try await apiService.getAssessments(page: 1, pageSize: 10)
            assessments = response.data
        } catch {
            errorMessage = error.localizedDescription
            apiService.handleError(error)
        }
        
        isLoading = false
    }
    
    private func loadCases() async {
        isLoading = true
        errorMessage = nil
        
        do {
            cases = try await apiService.getCases()
        } catch {
            errorMessage = error.localizedDescription
            apiService.handleError(error)
        }
        
        isLoading = false
    }
    
    private func createTestCase() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let request = CreateCaseRequest(
                title: "Test Case \(Date().timeIntervalSince1970)",
                description: "This is a test case created from the app",
                priority: .medium,
                category: "general"
            )
            
            let newCase = try await apiService.createCase(data: request)
            cases.insert(newCase, at: 0)
        } catch {
            errorMessage = error.localizedDescription
            apiService.handleError(error)
        }
        
        isLoading = false
    }
    
    private func priorityColor(_ priority: CasePriority) -> Color {
        switch priority {
        case .low: return Color.green
        case .medium: return Color.yellow
        case .high: return Color.orange
        case .urgent: return Color.red
        }
    }
}

// MARK: - APIService Extension for User ID

extension APIService {
    func getCurrentUserId() -> String? {
        return Auth.auth().currentUser?.uid
    }
}

#Preview {
    APIExampleView()
}

