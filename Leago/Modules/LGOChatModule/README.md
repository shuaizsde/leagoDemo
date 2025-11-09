# LGO Chat Module

A lightweight, native SwiftUI chat interface for the AI Copilot feature.

## Architecture

### Models
- **ChatMessage**: Simple message model with text, sender type, and timestamp

### ViewModels
- **ChatViewModel**: Handles message state, user input, and AI response simulation
  - `sendMessage()`: Sends user message and triggers AI response
  - `clearChat()`: Clears conversation history
  - TODO: Replace `generateAIResponse()` with actual AI API integration

### Views
- **LGOChatView**: Main chat interface with message list and input field
- **MessageBubble**: Individual message bubble component with styling

## Features
- ✅ Native SwiftUI (no external dependencies)
- ✅ Auto-scrolling to latest message
- ✅ User/AI message differentiation
- ✅ Loading indicator during AI response
- ✅ Timestamp display
- ✅ Clear chat functionality
- ✅ Multi-line text input support
- ✅ Keyboard return key sends message

## Usage

The chat view is integrated into the main app via `HomeView`:

```swift
NavigationView {
    LGOChatView()
}
```

## Next Steps

1. **Integrate AI API**: Replace the placeholder `generateAIResponse()` method with actual AI service (OpenAI, Anthropic, etc.)
2. **Persistence**: Add chat history persistence using Core Data or UserDefaults
3. **Markdown Support**: Add SwiftUI Markdown rendering for formatted AI responses
4. **Voice Input**: Optional voice-to-text feature
5. **Message Actions**: Copy, regenerate, or share message functionality

## Code Size
- Total: ~200 lines of code (4 files)
- Zero external dependencies
- 100% native SwiftUI

