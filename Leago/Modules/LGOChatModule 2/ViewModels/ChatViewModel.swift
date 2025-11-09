//
//  ChatViewModel.swift
//  Leago
//
//  Created by AI Assistant
//

import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    
    init() {
        // Add a welcome message
        addMessage(text: "Hello! I'm your AI Copilot. How can I assist you today?", isFromUser: false)
    }
    
    func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = inputText
        addMessage(text: userMessage, isFromUser: true)
        inputText = ""
        
        // Simulate AI response (replace with actual AI API call)
        Task {
            isLoading = true
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            
            let aiResponse = generateAIResponse(for: userMessage)
            addMessage(text: aiResponse, isFromUser: false)
            isLoading = false
        }
    }
    
    private func addMessage(text: String, isFromUser: Bool) {
        let message = ChatMessage(text: text, isFromUser: isFromUser)
        messages.append(message)
    }
    
    // TODO: Replace with actual AI API integration
    private func generateAIResponse(for userMessage: String) -> String {
        // Placeholder responses
        let responses = [
            "I understand. Let me help you with that.",
            "That's a great question! Here's what I think...",
            "I can definitely assist you with that.",
            "Let me process that information for you.",
            "Based on what you've told me, I'd suggest..."
        ]
        return responses.randomElement() ?? "I'm here to help!"
    }
    
    func clearChat() {
        messages.removeAll()
        addMessage(text: "Chat cleared. How can I help you?", isFromUser: false)
    }
}

