//
//  LGOChatView.swift
//  Leago
//
//  真实用户聊天视图 - 需要传入conversationId
//

import SwiftUI

struct LGOChatView: View {
    let conversationId: String
    
    @StateObject private var viewModel = ChatViewModel()
    @StateObject private var chatService = ChatService.shared
    @FocusState private var isInputFocused: Bool
    @Environment(\.dismiss) private var dismiss
    
    @State private var otherParticipant: (name: String, photoURL: String?)?
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        viewModel.deleteMessage(message)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                        
                        // Loading indicator
                        if viewModel.isLoading {
                            HStack {
                                ProgressView()
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                Spacer()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                .onChange(of: viewModel.messages.count) { _ in
                    // Auto-scroll to bottom when new message arrives
                    if let lastMessage = viewModel.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            Divider()
            
            // Input Area
            HStack(spacing: 12) {
                TextField("Type a message...", text: $viewModel.inputText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .focused($isInputFocused)
                    .lineLimit(1...5)
                    .onSubmit {
                        if !viewModel.inputText.isEmpty {
                            viewModel.sendMessage()
                        }
                    }
                
                Button(action: {
                    viewModel.sendMessage()
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .blue)
                }
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
        .navigationTitle(otherParticipant?.name ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadMessages(for: conversationId)
            loadOtherParticipant()
        }
        .onDisappear {
            viewModel.stopListening()
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }
    
    private func loadOtherParticipant() {
        Task {
            // 从conversations中获取对方用户信息
            if let conversation = chatService.conversations.first(where: { $0.id == conversationId }),
               let currentUserId = chatService.currentUserId {
                otherParticipant = conversation.getOtherParticipant(currentUserId: currentUserId).map { ($0.name, $0.photoURL) }
            }
        }
    }
}

// MARK: - 便捷构造器（用于旧代码兼容）

extension LGOChatView {
    /// 用于现有代码的兼容性 - 显示对话列表
    static var listView: some View {
        ConversationsListView()
    }
}

#Preview {
    NavigationView {
        LGOChatView(conversationId: "preview-conversation-id")
    }
}
