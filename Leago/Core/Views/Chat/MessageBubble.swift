//
//  MessageBubble.swift
//  Leago
//
//  消息气泡视图 - 支持真实用户聊天
//

import SwiftUI
import FirebaseAuth

struct MessageBubble: View {
    let message: ChatMessage
    
    private var isFromCurrentUser: Bool {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            return false
        }
        return message.senderId == currentUserId
    }
    
    var body: some View {
        HStack {
            if isFromCurrentUser { 
                Spacer(minLength: 60) 
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                // 显示发送者名称（如果不是当前用户）
                if !isFromCurrentUser {
                    Text(message.senderName)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 4)
                }
                
                // 消息内容
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(isFromCurrentUser ? Color.blue : Color(.systemGray5))
                    .foregroundColor(isFromCurrentUser ? .white : .primary)
                    .cornerRadius(18)
                
                // 时间戳和已读状态
                HStack(spacing: 4) {
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    // 已读状态（仅对当前用户发送的消息显示）
                    if isFromCurrentUser {
                        Image(systemName: message.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                            .font(.caption2)
                            .foregroundColor(message.isRead ? .blue : .gray)
                    }
                }
                .padding(.horizontal, 4)
            }
            .frame(maxWidth: 280, alignment: isFromCurrentUser ? .trailing : .leading)
            
            if !isFromCurrentUser { 
                Spacer(minLength: 60) 
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 12) {
        // 模拟对方的消息
        MessageBubble(message: ChatMessage(
            id: "1",
            conversationId: "preview-conv",
            senderId: "other-user-id",
            senderName: "Alice",
            senderPhotoURL: nil,
            text: "Hello! How can I help you?",
            timestamp: Date().addingTimeInterval(-300),
            isRead: true,
            type: .text
        ))
        
        // 模拟当前用户的消息（未读）
        MessageBubble(message: ChatMessage(
            id: "2",
            conversationId: "preview-conv",
            senderId: Auth.auth().currentUser?.uid ?? "current-user-id",
            senderName: "Me",
            senderPhotoURL: nil,
            text: "I need help with my application",
            timestamp: Date().addingTimeInterval(-120),
            isRead: false,
            type: .text
        ))
        
        // 模拟当前用户的消息（已读）
        MessageBubble(message: ChatMessage(
            id: "3",
            conversationId: "preview-conv",
            senderId: Auth.auth().currentUser?.uid ?? "current-user-id",
            senderName: "Me",
            senderPhotoURL: nil,
            text: "Thanks for your help!",
            timestamp: Date(),
            isRead: true,
            type: .text
        ))
    }
    .padding()
}
