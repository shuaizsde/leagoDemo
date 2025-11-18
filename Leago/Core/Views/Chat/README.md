# 💬 真实用户聊天系统

完整的Firebase实时聊天功能，支持一对一对话。

## 🎯 功能特性

### ✅ 核心功能
- **实时消息** - Firebase Firestore实时同步
- **对话管理** - 创建、查看、删除对话
- **用户搜索** - 搜索用户并开始对话
- **未读计数** - 自动跟踪未读消息
- **已读状态** - 消息已读/未读标记
- **消息删除** - 长按删除消息
- **时间戳** - 相对时间显示
- **头像显示** - 用户头像支持

### 🔥 Firebase集成
- 实时消息监听
- 自动同步
- 离线支持
- 安全规则

## 📂 文件结构

```
Core/
├── Models/Chat/
│   └── ChatMessage.swift           # 消息和对话模型
├── ViewModels/Chat/
│   └── ChatViewModel.swift         # 聊天和对话ViewModel
└── Views/Chat/
    ├── ConversationsListView.swift # 对话列表
    ├── ChatDetailView.swift        # 聊天详情
    ├── LGOChatView.swift           # (旧版，可删除)
    └── MessageBubble.swift         # (旧版，可删除)

Services/Chat/
└── ChatService.swift               # Firebase聊天服务
```

## 🚀 使用方法

### 1. 显示对话列表

```swift
import SwiftUI

struct MainView: View {
    var body: some View {
        TabView {
            ConversationsListView()
                .tabItem {
                    Label("Messages", systemImage: "message")
                }
        }
    }
}
```

### 2. 直接打开聊天

```swift
struct MyView: View {
    @State private var showChat = false
    let conversationId = "some-conversation-id"
    
    var body: some View {
        Button("Open Chat") {
            showChat = true
        }
        .sheet(isPresented: $showChat) {
            NavigationView {
                ChatDetailView(conversationId: conversationId)
            }
        }
    }
}
```

### 3. 创建新对话

```swift
struct MyView: View {
    @State private var showNewConversation = false
    @State private var selectedConversationId: String?
    
    var body: some View {
        Button("New Message") {
            showNewConversation = true
        }
        .sheet(isPresented: $showNewConversation) {
            NewConversationView { conversationId in
                selectedConversationId = conversationId
                // 导航到聊天...
            }
        }
    }
}
```

## 🔧 API使用

### ChatService

```swift
let chatService = ChatService.shared

// 开始监听对话
chatService.startListeningToConversations()

// 开始监听消息
chatService.startListeningToMessages(conversationId: "123")

// 发送消息
try await chatService.sendMessage(
    conversationId: "123",
    text: "Hello!",
    type: .text
)

// 创建对话
let conversationId = try await chatService.getOrCreateConversation(
    with: "user-id",
    otherUserName: "John Doe",
    otherUserPhotoURL: "https://..."
)

// 搜索用户
let users = try await chatService.searchUsers(query: "John")

// 删除消息
try await chatService.deleteMessage("message-id")

// 删除对话
try await chatService.deleteConversation("conversation-id")

// 停止监听
chatService.stopListeningToConversations()
chatService.stopListeningToMessages()
```

### ChatViewModel

```swift
@StateObject private var viewModel = ChatViewModel()

// 加载消息
viewModel.loadMessages(for: conversationId)

// 发送消息
viewModel.inputText = "Hello"
viewModel.sendMessage()

// 删除消息
viewModel.deleteMessage(message)

// 停止监听
viewModel.stopListening()

// 检查是否来自当前用户
let isFromMe = viewModel.isFromCurrentUser(message)
```

### ConversationsViewModel

```swift
@StateObject private var viewModel = ConversationsViewModel()

// 自动监听对话（init时）
// viewModel.conversations - 对话列表

// 搜索用户
viewModel.searchText = "John"
// viewModel.searchResults - 搜索结果

// 开始对话
let conversationId = await viewModel.startConversation(with: user)

// 删除对话
viewModel.deleteConversation(conversation)

// 获取未读数
let unread = viewModel.getUnreadCount(for: conversation)

// 获取对方信息
let other = viewModel.getOtherParticipant(from: conversation)
```

## 🗄️ Firebase数据结构

### Conversations Collection

```javascript
conversations/{conversationId}
{
  participant_ids: ["user1", "user2"],
  participant_names: {
    "user1": "Alice",
    "user2": "Bob"
  },
  participant_photos: {
    "user1": "https://...",
    "user2": "https://..."
  },
  last_message: "Hello!",
  last_message_timestamp: Timestamp,
  last_message_sender_id: "user1",
  unread_count: {
    "user1": 0,
    "user2": 5
  },
  created_at: Timestamp,
  updated_at: Timestamp
}
```

### Messages Collection

```javascript
messages/{messageId}
{
  conversation_id: "conversation123",
  sender_id: "user1",
  sender_name: "Alice",
  sender_photo_url: "https://...",
  text: "Hello!",
  type: "text",
  timestamp: Timestamp,
  is_read: false
}
```

## 🔐 Firebase安全规则

在Firebase Console中设置以下规则：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Conversations
    match /conversations/{conversationId} {
      allow read: if request.auth != null && 
        request.auth.uid in resource.data.participant_ids;
      
      allow create: if request.auth != null && 
        request.auth.uid in request.resource.data.participant_ids;
      
      allow update: if request.auth != null && 
        request.auth.uid in resource.data.participant_ids;
      
      allow delete: if request.auth != null && 
        request.auth.uid in resource.data.participant_ids;
    }
    
    // Messages
    match /messages/{messageId} {
      allow read: if request.auth != null && 
        exists(/databases/$(database)/documents/conversations/$(resource.data.conversation_id)) &&
        request.auth.uid in get(/databases/$(database)/documents/conversations/$(resource.data.conversation_id)).data.participant_ids;
      
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.sender_id;
      
      allow update: if request.auth != null;
      
      allow delete: if request.auth != null && 
        request.auth.uid == resource.data.sender_id;
    }
    
    // Users (for search)
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
  }
}
```

## 🎨 UI定制

### 自定义消息气泡

编辑 `MessageBubbleView`：

```swift
struct MessageBubbleView: View {
    // 修改颜色、圆角、字体等
    .background(isFromCurrentUser ? Color.blue : Color(.systemGray5))
    .cornerRadius(16) // 修改圆角
}
```

### 自定义头像

在 `ConversationRow` 或 `UserSearchRow` 中修改头像样式。

### 自定义时间格式

在 `Date` extension 中修改：

```swift
extension Date {
    func timeAgo() -> String {
        // 自定义时间格式
    }
}
```

## 📱 功能演示

### 对话列表
- 显示所有对话
- 未读消息计数徽章
- 最后消息预览
- 相对时间戳
- 滑动删除

### 聊天详情
- 实时消息更新
- 消息气泡（左/右对齐）
- 已读/未读状态
- 时间戳
- 长按删除消息
- 多行输入框
- 自动滚动到底部

### 新建对话
- 用户搜索
- 实时搜索结果
- 点击创建对话
- 自动导航到聊天

## 🐛 故障排除

### 消息不显示
1. 检查Firebase配置
2. 确认用户已登录
3. 检查Firestore安全规则
4. 查看控制台日志

### 无法发送消息
1. 确认conversationId有效
2. 检查用户认证状态
3. 验证Firestore权限

### 搜索不工作
1. 确保users集合存在
2. 检查display_name字段
3. 验证索引设置

## ⚡ 性能优化

### 消息分页
```swift
// 在ChatService中添加
func loadMoreMessages(conversationId: String, before: Date) async throws -> [ChatMessage]
```

### 图片消息
```swift
// 扩展MessageType
enum MessageType {
    case text
    case image(url: String)
    case file(url: String, name: String)
}
```

### 推送通知
使用Firebase Cloud Messaging发送新消息通知。

## 🔄 下一步

### 建议功能
- [ ] 群聊支持
- [ ] 图片/文件发送
- [ ] 语音消息
- [ ] 消息回复
- [ ] 消息转发
- [ ] 在线状态
- [ ] 正在输入指示器
- [ ] 消息搜索
- [ ] 推送通知

---

**🎉 享受您的实时聊天系统！**

