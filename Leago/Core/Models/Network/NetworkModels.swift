//
//  NetworkModels.swift
//  Leago
//
//  通用网络层模型
//

import Foundation

// MARK: - HTTP Method

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

// MARK: - API Error

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noData
    case decodingError(Error)
    case serverError(statusCode: Int, message: String?)
    case networkError(Error)
    case unauthorized
    case forbidden
    case notFound
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .serverError(let statusCode, let message):
            return "Server error (\(statusCode)): \(message ?? "Unknown error")"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        }
    }
}

// MARK: - API Response Wrapper

struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let statusCode: Int?
    
    enum CodingKeys: String, CodingKey {
        case success
        case data
        case message
        case statusCode = "status_code"
    }
}

// MARK: - Empty Response

struct EmptyResponse: Codable {
    // Used for endpoints that don't return data
}

// MARK: - Pagination

struct PaginatedResponse<T: Codable>: Codable {
    let data: [T]
    let page: Int
    let pageSize: Int
    let totalPages: Int
    let totalCount: Int
    
    enum CodingKeys: String, CodingKey {
        case data
        case page
        case pageSize = "page_size"
        case totalPages = "total_pages"
        case totalCount = "total_count"
    }
}

// MARK: - Request Protocol

protocol APIRequest {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var parameters: [String: Any]? { get }
    var body: Data? { get }
    var requiresAuth: Bool { get }
}

extension APIRequest {
    var headers: [String: String]? { nil }
    var parameters: [String: Any]? { nil }
    var body: Data? { nil }
    var requiresAuth: Bool { true }
}

