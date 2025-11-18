//
//  APIModels.swift
//  Leago
//
//  API相关的数据模型
//

import Foundation

// MARK: - User Models

struct UserProfile: Codable, Identifiable {
    let id: String
    let email: String
    let displayName: String
    let phoneNumber: String?
    let photoURL: String?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case phoneNumber = "phone_number"
        case photoURL = "photo_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct UserProfileUpdate: Codable {
    let displayName: String?
    let phoneNumber: String?
    let photoURL: String?
    
    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
        case phoneNumber = "phone_number"
        case photoURL = "photo_url"
    }
}

// MARK: - Assessment Models

struct Assessment: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let type: String
    let questions: [AssessmentQuestion]
    let status: String
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, type, questions, status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct AssessmentQuestion: Codable, Identifiable {
    let id: String
    let question: String
    let type: QuestionType
    let options: [String]?
    let required: Bool
    
    enum QuestionType: String, Codable {
        case multipleChoice = "multiple_choice"
        case text = "text"
        case yesNo = "yes_no"
        case rating = "rating"
    }
}

struct CreateAssessmentRequest: Codable {
    let title: String
    let description: String
    let type: String
}

struct SubmitAssessmentRequest: Codable {
    let answers: [AssessmentAnswer]
}

struct AssessmentAnswer: Codable {
    let questionId: String
    let answer: String
    
    enum CodingKeys: String, CodingKey {
        case questionId = "question_id"
        case answer
    }
}

struct AssessmentResult: Codable, Identifiable {
    let id: String
    let assessmentId: String
    let score: Double?
    let feedback: String?
    let completedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case assessmentId = "assessment_id"
        case score, feedback
        case completedAt = "completed_at"
    }
}

// MARK: - Chat Models

struct ChatMessageResponse: Codable, Identifiable {
    let id: String
    let content: String
    let senderId: String
    let senderName: String
    let timestamp: Date
    let isFromUser: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, content
        case senderId = "sender_id"
        case senderName = "sender_name"
        case timestamp
        case isFromUser = "is_from_user"
    }
}

struct SendMessageRequest: Codable {
    let content: String
    let recipientId: String?
    
    enum CodingKeys: String, CodingKey {
        case content
        case recipientId = "recipient_id"
    }
}

// MARK: - Case Models

struct CaseItem: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let status: CaseStatus
    let priority: CasePriority
    let createdBy: String
    let assignedTo: String?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, status, priority
        case createdBy = "created_by"
        case assignedTo = "assigned_to"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

enum CaseStatus: String, Codable, CaseIterable {
    case open = "open"
    case inProgress = "in_progress"
    case resolved = "resolved"
    case closed = "closed"
    
    var displayName: String {
        switch self {
        case .open: return "Open"
        case .inProgress: return "In Progress"
        case .resolved: return "Resolved"
        case .closed: return "Closed"
        }
    }
}

enum CasePriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case urgent = "urgent"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .urgent: return "Urgent"
        }
    }
}

struct CreateCaseRequest: Codable {
    let title: String
    let description: String
    let priority: CasePriority
    let category: String?
}

// MARK: - Common Response Models

struct SuccessResponse: Codable {
    let message: String
    let success: Bool
}

struct ErrorResponse: Codable {
    let error: String
    let message: String
    let statusCode: Int
    
    enum CodingKeys: String, CodingKey {
        case error, message
        case statusCode = "status_code"
    }
}

