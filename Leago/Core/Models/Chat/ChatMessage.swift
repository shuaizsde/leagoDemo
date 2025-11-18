//
//  ChatMessage.swift
//  Leago
//
//  真实用户聊天消息模型
//

import Foundation
import FirebaseFirestore

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: String
    let conversationId: String
    let senderId: String
    let senderName: String
    let senderPhotoURL: String?
    let text: String
    let timestamp: Date
    let isRead: Bool
    let type: MessageType
    
    enum MessageType: String, Codable {
        case text
        case image
        case file
        case system
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case conversationId = "conversation_id"
        case senderId = "sender_id"
        case senderName = "sender_name"
        case senderPhotoURL = "sender_photo_url"
        case text
        case timestamp
        case isRead = "is_read"
        case type
    }
    
    init(
        id: String = UUID().uuidString,
        conversationId: String,
        senderId: String,
        senderName: String,
        senderPhotoURL: String? = nil,
        text: String,
        timestamp: Date = Date(),
        isRead: Bool = false,
        type: MessageType = .text
    ) {
        self.id = id
        self.conversationId = conversationId
        self.senderId = senderId
        self.senderName = senderName
        self.senderPhotoURL = senderPhotoURL
        self.text = text
        self.timestamp = timestamp
        self.isRead = isRead
        self.type = type
    }
    
    // 从Firestore文档创建
    init?(document: DocumentSnapshot) {
        guard let data = document.data() else { return nil }
        
        self.id = document.documentID
        self.conversationId = data["conversation_id"] as? String ?? ""
        self.senderId = data["sender_id"] as? String ?? ""
        self.senderName = data["sender_name"] as? String ?? ""
        self.senderPhotoURL = data["sender_photo_url"] as? String
        self.text = data["text"] as? String ?? ""
        self.isRead = data["is_read"] as? Bool ?? false
        
        if let typeString = data["type"] as? String,
           let messageType = MessageType(rawValue: typeString) {
            self.type = messageType
        } else {
            self.type = .text
        }
        
        if let timestamp = data["timestamp"] as? Timestamp {
            self.timestamp = timestamp.dateValue()
        } else {
            self.timestamp = Date()
        }
    }
    
    // 转换为Firestore字典
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "conversation_id": conversationId,
            "sender_id": senderId,
            "sender_name": senderName,
            "text": text,
            "timestamp": Timestamp(date: timestamp),
            "is_read": isRead,
            "type": type.rawValue
        ]
        
        if let photoURL = senderPhotoURL {
            dict["sender_photo_url"] = photoURL
        }
        
        return dict
    }
    
    // 是否来自当前用户
    func isFromCurrentUser(_ currentUserId: String) -> Bool {
        return senderId == currentUserId
    }
}

// MARK: - Conversation Model

struct Conversation: Identifiable, Codable, Equatable {
    let id: String
    let participantIds: [String]
    let participantNames: [String: String]
    let participantPhotos: [String: String]
    let lastMessage: String?
    let lastMessageTimestamp: Date?
    let lastMessageSenderId: String?
    let unreadCount: [String: Int]
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case participantIds = "participant_ids"
        case participantNames = "participant_names"
        case participantPhotos = "participant_photos"
        case lastMessage = "last_message"
        case lastMessageTimestamp = "last_message_timestamp"
        case lastMessageSenderId = "last_message_sender_id"
        case unreadCount = "unread_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    init(
        id: String = UUID().uuidString,
        participantIds: [String],
        participantNames: [String: String] = [:],
        participantPhotos: [String: String] = [:],
        lastMessage: String? = nil,
        lastMessageTimestamp: Date? = nil,
        lastMessageSenderId: String? = nil,
        unreadCount: [String: Int] = [:],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.participantIds = participantIds
        self.participantNames = participantNames
        self.participantPhotos = participantPhotos
        self.lastMessage = lastMessage
        self.lastMessageTimestamp = lastMessageTimestamp
        self.lastMessageSenderId = lastMessageSenderId
        self.unreadCount = unreadCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // 从Firestore文档创建
    init?(document: DocumentSnapshot) {
        guard let data = document.data() else { return nil }
        
        self.id = document.documentID
        self.participantIds = data["participant_ids"] as? [String] ?? []
        self.participantNames = data["participant_names"] as? [String: String] ?? [:]
        self.participantPhotos = data["participant_photos"] as? [String: String] ?? [:]
        self.lastMessage = data["last_message"] as? String
        self.lastMessageSenderId = data["last_message_sender_id"] as? String
        
        if let unreadDict = data["unread_count"] as? [String: Int] {
            self.unreadCount = unreadDict
        } else {
            self.unreadCount = [:]
        }
        
        if let timestamp = data["last_message_timestamp"] as? Timestamp {
            self.lastMessageTimestamp = timestamp.dateValue()
        } else {
            self.lastMessageTimestamp = nil
        }
        
        if let createdTimestamp = data["created_at"] as? Timestamp {
            self.createdAt = createdTimestamp.dateValue()
        } else {
            self.createdAt = Date()
        }
        
        if let updatedTimestamp = data["updated_at"] as? Timestamp {
            self.updatedAt = updatedTimestamp.dateValue()
        } else {
            self.updatedAt = Date()
        }
    }
    
    // 转换为Firestore字典
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "participant_ids": participantIds,
            "participant_names": participantNames,
            "participant_photos": participantPhotos,
            "unread_count": unreadCount,
            "created_at": Timestamp(date: createdAt),
            "updated_at": Timestamp(date: updatedAt)
        ]
        
        if let lastMessage = lastMessage {
            dict["last_message"] = lastMessage
        }
        
        if let lastMessageTimestamp = lastMessageTimestamp {
            dict["last_message_timestamp"] = Timestamp(date: lastMessageTimestamp)
        }
        
        if let lastMessageSenderId = lastMessageSenderId {
            dict["last_message_sender_id"] = lastMessageSenderId
        }
        
        return dict
    }
    
    // 获取对方用户信息
    func getOtherParticipant(currentUserId: String) -> (id: String, name: String, photoURL: String?)? {
        guard let otherUserId = participantIds.first(where: { $0 != currentUserId }) else {
            return nil
        }
        
        let name = participantNames[otherUserId] ?? "Unknown User"
        let photoURL = participantPhotos[otherUserId]
        
        return (otherUserId, name, photoURL)
    }
    
    // 获取未读消息数
    func getUnreadCount(for userId: String) -> Int {
        return unreadCount[userId] ?? 0
    }
}
