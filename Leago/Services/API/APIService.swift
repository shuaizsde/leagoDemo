//
//  APIService.swift
//  Leago
//
//  API服务层 - 封装所有API调用
//

import Foundation
import FirebaseAuth

@MainActor
class APIService: ObservableObject {
    static let shared = APIService()
    
    private let httpClient = HTTPClient.shared
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {}
    
    // MARK: - Token Management
    
    /// 获取Firebase ID Token用于API认证
    private func getFirebaseToken() async throws -> String {
        guard let user = Auth.auth().currentUser else {
            throw APIError.unauthorized
        }
        return try await user.getIDToken()
    }
    
    /// 刷新认证token并存储
    func refreshAuthToken() async throws {
        let token = try await getFirebaseToken()
        UserDefaults.standard.set(token, forKey: "auth_token")
    }
    
    // MARK: - User API
    
    /// 获取用户信息
    func getUserProfile(userId: String) async throws -> UserProfile {
        try await refreshAuthToken()
        return try await httpClient.get(
            path: "/api/v1/users/\(userId)",
            requiresAuth: true
        )
    }
    
    /// 更新用户信息
    func updateUserProfile(userId: String, profile: UserProfileUpdate) async throws -> UserProfile {
        try await refreshAuthToken()
        return try await httpClient.put(
            path: "/api/v1/users/\(userId)",
            body: profile,
            requiresAuth: true
        )
    }
    
    // MARK: - Assessment API
    
    /// 获取评估列表
    func getAssessments(page: Int = 1, pageSize: Int = 20) async throws -> PaginatedResponse<Assessment> {
        try await refreshAuthToken()
        return try await httpClient.get(
            path: "/api/v1/assessments",
            parameters: ["page": page, "page_size": pageSize],
            requiresAuth: true
        )
    }
    
    /// 创建新评估
    func createAssessment(data: CreateAssessmentRequest) async throws -> Assessment {
        try await refreshAuthToken()
        return try await httpClient.post(
            path: "/api/v1/assessments",
            body: data,
            requiresAuth: true
        )
    }
    
    /// 获取评估详情
    func getAssessmentDetail(id: String) async throws -> Assessment {
        try await refreshAuthToken()
        return try await httpClient.get(
            path: "/api/v1/assessments/\(id)",
            requiresAuth: true
        )
    }
    
    /// 提交评估答案
    func submitAssessment(id: String, answers: SubmitAssessmentRequest) async throws -> AssessmentResult {
        try await refreshAuthToken()
        return try await httpClient.post(
            path: "/api/v1/assessments/\(id)/submit",
            body: answers,
            requiresAuth: true
        )
    }
    
    // MARK: - Chat API
    
    /// 获取聊天历史
    func getChatHistory(limit: Int = 50) async throws -> [ChatMessageResponse] {
        try await refreshAuthToken()
        return try await httpClient.get(
            path: "/api/v1/chat/history",
            parameters: ["limit": limit],
            requiresAuth: true
        )
    }
    
    /// 发送聊天消息
    func sendChatMessage(message: SendMessageRequest) async throws -> ChatMessageResponse {
        try await refreshAuthToken()
        return try await httpClient.post(
            path: "/api/v1/chat/messages",
            body: message,
            requiresAuth: true
        )
    }
    
    // MARK: - Case API
    
    /// 获取案例列表
    func getCases(status: String? = nil) async throws -> [CaseItem] {
        try await refreshAuthToken()
        var parameters: [String: Any] = [:]
        if let status = status {
            parameters["status"] = status
        }
        return try await httpClient.get(
            path: "/api/v1/cases",
            parameters: parameters.isEmpty ? nil : parameters,
            requiresAuth: true
        )
    }
    
    /// 创建新案例
    func createCase(data: CreateCaseRequest) async throws -> CaseItem {
        try await refreshAuthToken()
        return try await httpClient.post(
            path: "/api/v1/cases",
            body: data,
            requiresAuth: true
        )
    }
    
    /// 更新案例状态
    func updateCaseStatus(caseId: String, status: String) async throws -> CaseItem {
        try await refreshAuthToken()
        return try await httpClient.put(
            path: "/api/v1/cases/\(caseId)/status",
            body: ["status": status],
            requiresAuth: true
        )
    }
    
    // MARK: - Helper Methods
    
    /// 通用错误处理
    func handleError(_ error: Error) {
        if let apiError = error as? APIError {
            errorMessage = apiError.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
        print("❌ API Error: \(error.localizedDescription)")
    }
}

