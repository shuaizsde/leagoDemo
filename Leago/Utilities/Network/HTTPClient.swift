//
//  HTTPClient.swift
//  Leago
//
//  通用HTTP客户端 - 处理所有网络请求
//

import Foundation

@MainActor
class HTTPClient {
    static let shared = HTTPClient()
    
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    // Base URL - 可以根据环境配置
    private var baseURL: String {
        #if DEBUG
        return "https://api-dev.leago.com" // 开发环境
        #else
        return "https://api.leago.com" // 生产环境
        #endif
    }
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 300
        self.session = URLSession(configuration: configuration)
        
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
        self.encoder.keyEncodingStrategy = .convertToSnakeCase
    }
    
    // MARK: - Generic Request
    
    func request<T: Codable>(
        _ request: APIRequest,
        responseType: T.Type
    ) async throws -> T {
        let urlRequest = try buildURLRequest(from: request)
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            try validateResponse(httpResponse, data: data)
            
            return try decoder.decode(T.self, from: data)
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - GET Request
    
    func get<T: Codable>(
        path: String,
        parameters: [String: Any]? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        let request = SimpleAPIRequest(
            path: path,
            method: .get,
            parameters: parameters,
            requiresAuth: requiresAuth
        )
        return try await self.request(request, responseType: T.self)
    }
    
    // MARK: - POST Request
    
    func post<T: Codable, B: Encodable>(
        path: String,
        body: B,
        requiresAuth: Bool = true
    ) async throws -> T {
        let bodyData = try encoder.encode(body)
        let request = SimpleAPIRequest(
            path: path,
            method: .post,
            body: bodyData,
            requiresAuth: requiresAuth
        )
        return try await self.request(request, responseType: T.self)
    }
    
    func post<T: Codable>(
        path: String,
        parameters: [String: Any]? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        let bodyData = parameters != nil ? try JSONSerialization.data(withJSONObject: parameters!) : nil
        let request = SimpleAPIRequest(
            path: path,
            method: .post,
            body: bodyData,
            requiresAuth: requiresAuth
        )
        return try await self.request(request, responseType: T.self)
    }
    
    // MARK: - PUT Request
    
    func put<T: Codable, B: Encodable>(
        path: String,
        body: B,
        requiresAuth: Bool = true
    ) async throws -> T {
        let bodyData = try encoder.encode(body)
        let request = SimpleAPIRequest(
            path: path,
            method: .put,
            body: bodyData,
            requiresAuth: requiresAuth
        )
        return try await self.request(request, responseType: T.self)
    }
    
    // MARK: - DELETE Request
    
    func delete<T: Codable>(
        path: String,
        requiresAuth: Bool = true
    ) async throws -> T {
        let request = SimpleAPIRequest(
            path: path,
            method: .delete,
            requiresAuth: requiresAuth
        )
        return try await self.request(request, responseType: T.self)
    }
    
    // MARK: - Helper Methods
    
    private func buildURLRequest(from request: APIRequest) throws -> URLRequest {
        // Build full URL
        var urlString = baseURL + request.path
        
        // Add query parameters for GET requests
        if let parameters = request.parameters, request.method == .get {
            var components = URLComponents(string: urlString)
            components?.queryItems = parameters.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
            urlString = components?.url?.absoluteString ?? urlString
        }
        
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        
        // Set default headers
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        
        // Add custom headers
        request.headers?.forEach { key, value in
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }
        
        // Add auth token if required
        if request.requiresAuth, let token = getAuthToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Set body for non-GET requests
        if request.method != .get {
            urlRequest.httpBody = request.body
        }
        
        return urlRequest
    }
    
    private func validateResponse(_ response: HTTPURLResponse, data: Data) throws {
        switch response.statusCode {
        case 200...299:
            return
        case 401:
            throw APIError.unauthorized
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        default:
            let message = try? JSONDecoder().decode([String: String].self, from: data)["message"]
            throw APIError.serverError(statusCode: response.statusCode, message: message)
        }
    }
    
    private func getAuthToken() -> String? {
        // 从Firebase获取当前用户的ID token
        // 这个方法应该与AuthenticationService集成
        return UserDefaults.standard.string(forKey: "auth_token")
    }
}

// MARK: - Simple API Request

private struct SimpleAPIRequest: APIRequest {
    let path: String
    let method: HTTPMethod
    let headers: [String: String]?
    let parameters: [String: Any]?
    let body: Data?
    let requiresAuth: Bool
    
    init(
        path: String,
        method: HTTPMethod,
        headers: [String: String]? = nil,
        parameters: [String: Any]? = nil,
        body: Data? = nil,
        requiresAuth: Bool = true
    ) {
        self.path = path
        self.method = method
        self.headers = headers
        self.parameters = parameters
        self.body = body
        self.requiresAuth = requiresAuth
    }
}

