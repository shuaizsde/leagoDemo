//
//  ChatMessage.swift
//  Leago
//
//  Created by AI Assistant
//

import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id: String
    let text: String
    let isFromUser: Bool
    let timestamp: Date
    
    init(id: String = UUID().uuidString, text: String, isFromUser: Bool, timestamp: Date = Date()) {
        self.id = id
        self.text = text
        self.isFromUser = isFromUser
        self.timestamp = timestamp
    }
}

