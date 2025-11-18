//
//  ChatService.swift
//  Leago
//
//  Firebase聊天服务 - 实时消息
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

@MainActor
class ChatService: ObservableObject {
    static let shared = ChatService()
    
    private let db = Firestore.firestore()
    private var conversationsListener: ListenerRegistration?
    private var messagesListener: ListenerRegistration?
    
    @Published var conversations: [Conversation] = []
    @Published var currentMessages: [ChatMessage] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private init() {}
    
    // MARK: - Current User
    
    var currentUserId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    var currentUserName: String? {
        return Auth.auth().currentUser?.displayName
    }
    
    var currentUserPhotoURL: String? {
        return Auth.auth().currentUser?.photoURL?.absoluteString
    }
    
    // MARK: - Conversations
    
    /// 开始监听用户的所有对话
    func startListeningToConversations() {
        guard let userId = currentUserId else {
            errorMessage = "No user logged in"
            return
        }
        
        print("👂 Starting to listen to conversations for user: \(userId)")
        
        conversationsListener = db.collection("conversations")
            .whereField("participant_ids", arrayContains: userId)
            .order(by: "updated_at", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error listening to conversations: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No conversations found")
                    return
                }
                
                self.conversations = documents.compactMap { Conversation(document: $0) }
                print("✅ Loaded \(self.conversations.count) conversations")
            }
    }
    
    /// 停止监听对话
    func stopListeningToConversations() {
        conversationsListener?.remove()
        conversationsListener = nil
        print("🛑 Stopped listening to conversations")
    }
    
    /// 创建或获取一对一对话
    func getOrCreateConversation(with otherUserId: String, otherUserName: String, otherUserPhotoURL: String? = nil) async throws -> String {
        guard let currentUserId = currentUserId,
              let currentUserName = currentUserName else {
            throw ChatError.notAuthenticated
        }
        
        // 检查是否已存在对话
        let existingConversations = try await db.collection("conversations")
            .whereField("participant_ids", arrayContains: currentUserId)
            .getDocuments()
        
        for document in existingConversations.documents {
            if let conversation = Conversation(document: document),
               conversation.participantIds.contains(otherUserId) {
                print("✅ Found existing conversation: \(conversation.id)")
                return conversation.id
            }
        }
        
        // 创建新对话
        let conversationId = UUID().uuidString
        var participantNames: [String: String] = [
            currentUserId: currentUserName,
            otherUserId: otherUserName
        ]
        
        var participantPhotos: [String: String] = [:]
        if let currentPhotoURL = currentUserPhotoURL {
            participantPhotos[currentUserId] = currentPhotoURL
        }
        if let otherPhotoURL = otherUserPhotoURL {
            participantPhotos[otherUserId] = otherPhotoURL
        }
        
        let conversation = Conversation(
            id: conversationId,
            participantIds: [currentUserId, otherUserId],
            participantNames: participantNames,
            participantPhotos: participantPhotos,
            unreadCount: [currentUserId: 0, otherUserId: 0]
        )
        
        try await db.collection("conversations")
            .document(conversationId)
            .setData(conversation.dictionary)
        
        print("✅ Created new conversation: \(conversationId)")
        return conversationId
    }
    
    /// 删除对话
    func deleteConversation(_ conversationId: String) async throws {
        // 删除对话中的所有消息
        let messages = try await db.collection("messages")
            .whereField("conversation_id", isEqualTo: conversationId)
            .getDocuments()
        
        let batch = db.batch()
        for document in messages.documents {
            batch.deleteDocument(document.reference)
        }
        
        // 删除对话
        let conversationRef = db.collection("conversations").document(conversationId)
        batch.deleteDocument(conversationRef)
        
        try await batch.commit()
        print("✅ Deleted conversation: \(conversationId)")
    }
    
    // MARK: - Messages
    
    /// 开始监听特定对话的消息
    func startListeningToMessages(conversationId: String) {
        stopListeningToMessages()
        
        print("👂 Starting to listen to messages for conversation: \(conversationId)")
        
        messagesListener = db.collection("messages")
            .whereField("conversation_id", isEqualTo: conversationId)
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error listening to messages: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No messages found")
                    return
                }
                
                self.currentMessages = documents.compactMap { ChatMessage(document: $0) }
                print("✅ Loaded \(self.currentMessages.count) messages")
                
                // 标记消息为已读
                Task {
                    await self.markMessagesAsRead(conversationId: conversationId)
                }
            }
    }
    
    /// 停止监听消息
    func stopListeningToMessages() {
        messagesListener?.remove()
        messagesListener = nil
        currentMessages.removeAll()
        print("🛑 Stopped listening to messages")
    }
    
    /// 发送消息
    func sendMessage(conversationId: String, text: String, type: ChatMessage.MessageType = .text) async throws {
        guard let senderId = currentUserId,
              let senderName = currentUserName else {
            throw ChatError.notAuthenticated
        }
        
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ChatError.emptyMessage
        }
        
        let messageId = UUID().uuidString
        let message = ChatMessage(
            id: messageId,
            conversationId: conversationId,
            senderId: senderId,
            senderName: senderName,
            senderPhotoURL: currentUserPhotoURL,
            text: text,
            timestamp: Date(),
            isRead: false,
            type: type
        )
        
        // 保存消息
        try await db.collection("messages")
            .document(messageId)
            .setData(message.dictionary)
        
        // 更新对话的最后消息
        try await updateConversationLastMessage(
            conversationId: conversationId,
            lastMessage: text,
            senderId: senderId
        )
        
        print("✅ Sent message: \(messageId)")
    }
    
    /// 更新对话的最后消息
    private func updateConversationLastMessage(conversationId: String, lastMessage: String, senderId: String) async throws {
        let conversationRef = db.collection("conversations").document(conversationId)
        let conversationDoc = try await conversationRef.getDocument()
        
        guard let conversation = Conversation(document: conversationDoc) else {
            throw ChatError.conversationNotFound
        }
        
        var newUnreadCount = conversation.unreadCount
        // 为其他参与者增加未读计数
        for participantId in conversation.participantIds where participantId != senderId {
            newUnreadCount[participantId] = (newUnreadCount[participantId] ?? 0) + 1
        }
        
        try await conversationRef.updateData([
            "last_message": lastMessage,
            "last_message_timestamp": Timestamp(date: Date()),
            "last_message_sender_id": senderId,
            "updated_at": Timestamp(date: Date()),
            "unread_count": newUnreadCount
        ])
    }
    
    /// 标记消息为已读
    func markMessagesAsRead(conversationId: String) async {
        guard let currentUserId = currentUserId else { return }
        
        do {
            // 重置当前用户的未读计数
            try await db.collection("conversations")
                .document(conversationId)
                .updateData([
                    "unread_count.\(currentUserId)": 0
                ])
            
            // 标记所有未读消息为已读
            let unreadMessages = try await db.collection("messages")
                .whereField("conversation_id", isEqualTo: conversationId)
                .whereField("sender_id", isNotEqualTo: currentUserId)
                .whereField("is_read", isEqualTo: false)
                .getDocuments()
            
            let batch = db.batch()
            for document in unreadMessages.documents {
                batch.updateData(["is_read": true], forDocument: document.reference)
            }
            
            if !unreadMessages.documents.isEmpty {
                try await batch.commit()
                print("✅ Marked \(unreadMessages.documents.count) messages as read")
            }
        } catch {
            print("❌ Error marking messages as read: \(error.localizedDescription)")
        }
    }
    
    /// 删除消息
    func deleteMessage(_ messageId: String) async throws {
        try await db.collection("messages")
            .document(messageId)
            .delete()
        print("✅ Deleted message: \(messageId)")
    }
    
    // MARK: - User Search
    
    /// 搜索用户（用于创建新对话）
    func searchUsers(query: String) async throws -> [UserProfile] {
        guard !query.isEmpty else { return [] }
        guard let currentUserId = currentUserId else { return [] }
        
        print("🔍 Searching for users with query: '\(query)'")
        
        // 方法1: 通过 display_name 前缀搜索
        let nameSnapshot = try await db.collection("users")
            .whereField("display_name", isGreaterThanOrEqualTo: query)
            .whereField("display_name", isLessThan: query + "\u{f8ff}")
            .limit(to: 20)
            .getDocuments()
        
        // 方法2: 通过 email 前缀搜索
        let emailSnapshot = try await db.collection("users")
            .whereField("email", isGreaterThanOrEqualTo: query.lowercased())
            .whereField("email", isLessThan: query.lowercased() + "\u{f8ff}")
            .limit(to: 20)
            .getDocuments()
        
        // 合并结果并去重
        var userDict: [String: UserProfile] = [:]
        
        let allDocuments = nameSnapshot.documents + emailSnapshot.documents
        
        for document in allDocuments {
            // 排除当前用户
            if document.documentID == currentUserId {
                continue
            }
            
            if let user = parseUserProfile(from: document) {
                userDict[user.id] = user
            }
        }
        
        let results = Array(userDict.values)
        print("✅ Found \(results.count) users")
        
        return results
    }
    
    /// 获取所有用户（用于开发测试）
    func getAllUsers() async throws -> [UserProfile] {
        guard let currentUserId = currentUserId else { return [] }
        
        print("📋 Fetching all users...")
        
        let snapshot = try await db.collection("users")
            .limit(to: 50)
            .getDocuments()
        
        let users = snapshot.documents.compactMap { document -> UserProfile? in
            // 排除当前用户
            if document.documentID == currentUserId {
                return nil
            }
            return parseUserProfile(from: document)
        }
        
        print("✅ Fetched \(users.count) users")
        return users
    }
    
    /// 从 Firestore 文档解析用户信息
    private func parseUserProfile(from document: DocumentSnapshot) -> UserProfile? {
        guard let data = document.data() as? [String: Any] else { return nil }
        
        let id = document.documentID
        let email = data["email"] as? String ?? ""
        let displayName = data["display_name"] as? String ?? ""
        let phoneNumber = data["phone_number"] as? String
        let photoURL = data["photo_url"] as? String
        
        let createdAt: Date
        if let timestamp = data["created_at"] as? Timestamp {
            createdAt = timestamp.dateValue()
        } else {
            createdAt = Date()
        }
        
        let updatedAt: Date
        if let timestamp = data["updated_at"] as? Timestamp {
            updatedAt = timestamp.dateValue()
        } else {
            updatedAt = Date()
        }
        
        return UserProfile(
            id: id,
            email: email,
            displayName: displayName,
            phoneNumber: phoneNumber,
            photoURL: photoURL,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        stopListeningToConversations()
        stopListeningToMessages()
    }
}

// MARK: - Chat Errors

enum ChatError: LocalizedError {
    case notAuthenticated
    case conversationNotFound
    case emptyMessage
    case invalidUser
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User not authenticated"
        case .conversationNotFound:
            return "Conversation not found"
        case .emptyMessage:
            return "Message cannot be empty"
        case .invalidUser:
            return "Invalid user"
        }
    }
}

