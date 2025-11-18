//
//  ChatViewModel.swift
//  Leago
//
//  真实用户聊天ViewModel
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let chatService = ChatService.shared
    private var cancellables = Set<AnyCancellable>()
    
    var conversationId: String?
    
    init() {
        // 订阅ChatService的消息更新
        chatService.$currentMessages
            .assign(to: &$messages)
        
        chatService.$errorMessage
            .assign(to: &$errorMessage)
        
        chatService.$isLoading
            .assign(to: &$isLoading)
    }
    
    // MARK: - Message Actions
    
    func loadMessages(for conversationId: String) {
        self.conversationId = conversationId
        chatService.startListeningToMessages(conversationId: conversationId)
    }
    
    func sendMessage() {
        guard let conversationId = conversationId else {
            errorMessage = "No active conversation"
            return
        }
        
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        let messageText = inputText
        inputText = "" // 立即清空输入框
        
        Task {
            do {
                try await chatService.sendMessage(
                    conversationId: conversationId,
                    text: messageText
                )
            } catch {
                errorMessage = error.localizedDescription
                print("❌ Error sending message: \(error.localizedDescription)")
            }
        }
    }
    
    func deleteMessage(_ message: ChatMessage) {
        Task {
            do {
                try await chatService.deleteMessage(message.id)
            } catch {
                errorMessage = error.localizedDescription
                print("❌ Error deleting message: \(error.localizedDescription)")
            }
        }
    }
    
    func stopListening() {
        chatService.stopListeningToMessages()
        conversationId = nil
    }
    
    // MARK: - Helper
    
    func isFromCurrentUser(_ message: ChatMessage) -> Bool {
        guard let currentUserId = chatService.currentUserId else {
            return false
        }
        return message.isFromCurrentUser(currentUserId)
    }
    
    deinit {
        // stopListening需要在MainActor上调用，但deinit不能是异步的
        // 视图disappear时已经调用stopListening()，所以这里不需要再调用
        // 如果需要，可以用 Task { @MainActor in self.stopListening() }
    }
}

// MARK: - Conversations ViewModel

@MainActor
class ConversationsViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    @Published var searchResults: [UserProfile] = []
    @Published var isSearching: Bool = false
    
    private let chatService = ChatService.shared
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: Task<Void, Never>?
    
    init() {
        // 订阅ChatService的对话更新
        chatService.$conversations
            .assign(to: &$conversations)
        
        chatService.$errorMessage
            .assign(to: &$errorMessage)
        
        // 监听搜索文本变化
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.performSearch(query: query)
            }
            .store(in: &cancellables)
        
        // 开始监听对话
        startListening()
    }
    
    func startListening() {
        chatService.startListeningToConversations()
    }
    
    func stopListening() {
        chatService.stopListeningToConversations()
    }
    
    func deleteConversation(_ conversation: Conversation) {
        Task {
            do {
                try await chatService.deleteConversation(conversation.id)
            } catch {
                errorMessage = error.localizedDescription
                print("❌ Error deleting conversation: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - User Search
    
    private func performSearch(query: String) {
        searchTask?.cancel()
        
        // 如果搜索框为空，加载所有用户
        if query.isEmpty {
            loadAllUsers()
            return
        }
        
        isSearching = true
        
        searchTask = Task {
            do {
                let results = try await chatService.searchUsers(query: query)
                
                if !Task.isCancelled {
                    searchResults = results
                    print("🔍 Search returned \(results.count) results for '\(query)'")
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = error.localizedDescription
                    print("❌ Search error: \(error.localizedDescription)")
                }
            }
            
            isSearching = false
        }
    }
    
    /// 加载所有用户（用于显示用户列表）
    func loadAllUsers() {
        searchTask?.cancel()
        
        isSearching = true
        
        searchTask = Task {
            do {
                let results = try await chatService.getAllUsers()
                
                if !Task.isCancelled {
                    searchResults = results
                    print("📋 Loaded \(results.count) users")
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = error.localizedDescription
                    print("❌ Error loading users: \(error.localizedDescription)")
                }
            }
            
            isSearching = false
        }
    }
    
    func startConversation(with user: UserProfile) async -> String? {
        do {
            let conversationId = try await chatService.getOrCreateConversation(
                with: user.id,
                otherUserName: user.displayName,
                otherUserPhotoURL: user.photoURL
            )
            searchText = ""
            searchResults = []
            return conversationId
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error starting conversation: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Helper
    
    func getUnreadCount(for conversation: Conversation) -> Int {
        guard let currentUserId = chatService.currentUserId else {
            return 0
        }
        return conversation.getUnreadCount(for: currentUserId)
    }
    
    func getOtherParticipant(from conversation: Conversation) -> (name: String, photoURL: String?)? {
        guard let currentUserId = chatService.currentUserId,
              let other = conversation.getOtherParticipant(currentUserId: currentUserId) else {
            return nil
        }
        return (other.name, other.photoURL)
    }
    
    deinit {
        // stopListening需要在MainActor上调用，但deinit不能是异步的
        // 视图disappear时已经调用stopListening()，所以这里不需要再调用
        searchTask?.cancel()
    }
}
