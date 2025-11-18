# 联系人搜索问题排查指南

## 📋 问题概述

"找不到联系人" 的问题通常由以下原因导致：
1. Firestore 数据库中没有用户数据
2. `display_name` 字段格式不正确
3. Firestore 索引未配置
4. 搜索逻辑问题

## ✅ 已完成的改进

### 前端（iOS Swift）

#### 1. **改进用户搜索功能** (`ChatService.swift`)
- ✨ 支持通过 `display_name` 和 `email` 两种方式搜索
- ✨ 添加 `getAllUsers()` 方法显示所有用户（开发测试用）
- ✨ 自动排除当前登录用户
- ✨ 去重合并搜索结果

#### 2. **改进 ConversationsViewModel** (`ChatViewModel.swift`)
- ✨ 搜索框为空时自动显示所有用户
- ✨ 添加 `loadAllUsers()` 方法
- ✨ 更详细的日志输出

#### 3. **修复 AuthenticationService** (`AuthenticationService.swift`)
- ✅ 统一使用 `display_name`（snake_case）字段
- ✅ 保存用户头像 URL (`photo_url`)
- ✅ 为所有登录方式（Email、Google、Apple）保存正确的用户信息
- ✅ 添加 `created_at`、`updated_at`、`last_login_at` 时间戳

## 🔧 后端配置（Firebase Firestore）

### 1. **数据库结构**

#### `users` 集合
```javascript
{
  "uid": "user_unique_id",
  "email": "user@example.com",
  "display_name": "User Name",        // ⚠️ 关键字段，用于搜索
  "phone_number": "+1234567890",      // 可选
  "photo_url": "https://...",         // 可选
  "created_at": Timestamp,
  "updated_at": Timestamp,
  "last_login_at": Timestamp
}
```

#### `conversations` 集合
```javascript
{
  "participant_ids": ["user_id_1", "user_id_2"],
  "participant_names": {
    "user_id_1": "User 1 Name",
    "user_id_2": "User 2 Name"
  },
  "participant_photos": {
    "user_id_1": "https://...",
    "user_id_2": "https://..."
  },
  "last_message": "最后一条消息",
  "last_message_timestamp": Timestamp,
  "last_message_sender_id": "user_id",
  "unread_count": {
    "user_id_1": 0,
    "user_id_2": 1
  },
  "created_at": Timestamp,
  "updated_at": Timestamp
}
```

#### `messages` 集合
```javascript
{
  "conversation_id": "conversation_id",
  "sender_id": "user_id",
  "sender_name": "User Name",
  "sender_photo_url": "https://...",
  "text": "消息内容",
  "timestamp": Timestamp,
  "is_read": false,
  "type": "text"  // text, image, file, system
}
```

### 2. **Firestore 索引配置**

在 Firebase Console 中配置以下索引：

#### 索引 1: users 搜索（按 display_name）
- Collection: `users`
- Fields:
  - `display_name` (Ascending)
  - `created_at` (Descending)

#### 索引 2: users 搜索（按 email）
- Collection: `users`
- Fields:
  - `email` (Ascending)
  - `created_at` (Descending)

#### 索引 3: conversations 查询
- Collection: `conversations`
- Fields:
  - `participant_ids` (Array)
  - `updated_at` (Descending)

#### 索引 4: messages 查询
- Collection: `messages`
- Fields:
  - `conversation_id` (Ascending)
  - `timestamp` (Ascending)

### 3. **Firestore 安全规则**

更新 Firestore Security Rules：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // 用户数据规则
    match /users/{userId} {
      // 允许所有已认证用户读取任何用户信息（用于搜索）
      allow read: if request.auth != null;
      // 只允许用户更新自己的信息
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // 对话规则
    match /conversations/{conversationId} {
      // 只允许对话参与者读写
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participant_ids;
    }
    
    // 消息规则
    match /messages/{messageId} {
      // 允许已认证用户读取（会在应用层过滤）
      allow read: if request.auth != null;
      // 只允许消息发送者创建
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.sender_id;
      // 允许消息发送者删除自己的消息
      allow delete: if request.auth != null && 
        request.auth.uid == resource.data.sender_id;
    }
  }
}
```

## 🧪 测试步骤

### 第 1 步：创建测试用户

1. **在应用中注册 3-5 个测试账户**
   ```
   用户1: test1@example.com / password: Test123456
   用户2: test2@example.com / password: Test123456
   用户3: test3@example.com / password: Test123456
   ```

2. **使用不同的显示名称**
   ```
   用户1: "张三"
   用户2: "李四"
   用户3: "王五"
   ```

### 第 2 步：验证数据库

1. 打开 Firebase Console
2. 进入 Firestore Database
3. 检查 `users` 集合
4. 确认每个用户都有：
   - ✅ `uid`
   - ✅ `email`
   - ✅ `display_name` （⚠️ 关键）
   - ✅ `created_at`
   - ✅ `updated_at`

### 第 3 步：测试搜索功能

1. **登录用户1**
2. **进入聊天页面**（Messages tab）
3. **点击新建对话按钮**（右上角铅笔图标）
4. **测试搜索**：
   - 留空搜索框 → 应该显示所有其他用户（用户2、用户3）
   - 输入 "李" → 应该找到 "李四"
   - 输入 "test2" → 应该找到 test2@example.com

### 第 4 步：查看日志

在 Xcode Console 中检查日志：

```
✅ 成功的日志示例：
🔍 Searching for users with query: '李'
✅ Found 1 users

❌ 失败的日志示例：
🔍 Searching for users with query: '李'
❌ Search error: ...
```

## 🐛 常见问题排查

### 问题 1: 搜索返回 0 个结果

**可能原因**：
1. 数据库中没有用户
2. `display_name` 字段缺失

**解决方案**：
```swift
// 在 Xcode Console 运行，手动添加测试数据
// 或者重新注册一个新账户
```

### 问题 2: Firestore 权限错误

**错误信息**：
```
Missing or insufficient permissions
```

**解决方案**：
1. 检查 Firestore Security Rules
2. 确保已登录
3. 在 Firebase Console 临时设置为测试模式：
   ```javascript
   allow read, write: if true; // ⚠️ 仅用于测试！
   ```

### 问题 3: 索引缺失错误

**错误信息**：
```
The query requires an index...
```

**解决方案**：
1. 点击错误信息中的链接，自动创建索引
2. 等待 2-5 分钟索引生效
3. 重试搜索

## 📱 开发调试功能

### 临时显示所有用户（无需搜索）

修改 `ConversationsListView.swift` 在视图加载时自动显示所有用户：

```swift
.onAppear {
    // 开发模式：自动加载所有用户
    #if DEBUG
    viewModel.loadAllUsers()
    #endif
}
```

### 手动触发 Firestore 数据同步

在 `AuthenticationService.swift` 中，登录成功后强制同步：

```swift
// 登录后更新用户信息
try await saveUserToFirestore(
    uid: result.user.uid,
    email: result.user.email ?? "",
    name: result.user.displayName ?? "User",
    photoURL: result.user.photoURL?.absoluteString
)
```

## 🎯 验证清单

- [ ] Firebase Console 中 `users` 集合有数据
- [ ] 每个用户都有 `display_name` 字段
- [ ] Firestore Security Rules 允许读取 users
- [ ] 在应用中能看到搜索框
- [ ] 搜索框为空时显示所有用户
- [ ] 输入用户名能搜索到结果
- [ ] 输入邮箱能搜索到结果
- [ ] 点击用户能创建对话

## 💡 最佳实践

1. **开发阶段**：
   - 使用宽松的 Security Rules 便于测试
   - 启用详细日志
   - 创建多个测试账户

2. **生产环境**：
   - 使用严格的 Security Rules
   - 添加搜索频率限制
   - 实现用户隐私设置

3. **性能优化**：
   - 限制搜索结果数量（当前：20）
   - 使用 debounce 延迟搜索（当前：500ms）
   - 缓存搜索结果

## 📞 联系支持

如果问题仍然存在：
1. 查看 Xcode Console 的完整错误日志
2. 检查 Firebase Console 的 Firestore 数据
3. 确认网络连接正常
4. 尝试退出登录重新登录

---

**最后更新**: 2025-11-18

