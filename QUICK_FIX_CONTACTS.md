# 🚀 联系人搜索快速修复指南

## 📝 问题：找不到联系人

你遇到的"找不到联系人"问题已经修复！以下是快速解决步骤。

## ✅ 已完成的修改

### 1️⃣ **改进搜索功能**
- ✨ 支持按用户名和邮箱搜索
- ✨ 搜索框为空时显示所有用户
- ✨ 自动排除当前登录用户

### 2️⃣ **修复用户数据保存**
- ✅ 统一使用 `display_name` 字段
- ✅ 保存用户头像 URL
- ✅ 支持所有登录方式（Email、Google、Apple）

## 🔧 需要你做的事情

### 前端（iOS App）✅ 已完成

代码已经修改完成，无需额外操作！修改的文件：
- `ChatService.swift` - 搜索功能优化
- `ChatViewModel.swift` - ViewModel 改进
- `AuthenticationService.swift` - 数据保存修复

### 后端（Firebase Firestore）⚠️ 需要配置

#### 步骤 1: 检查 Firestore Security Rules

1. 打开 [Firebase Console](https://console.firebase.google.com)
2. 选择你的项目
3. 进入 **Firestore Database** → **规则（Rules）**
4. 确保规则允许已认证用户读取 users 集合：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // 允许所有已认证用户搜索其他用户
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /conversations/{conversationId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participant_ids;
    }
    
    match /messages/{messageId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.sender_id;
      allow delete: if request.auth != null && 
        request.auth.uid == resource.data.sender_id;
    }
  }
}
```

5. 点击 **发布（Publish）**

#### 步骤 2: 创建测试数据

**选项 A: 在应用中注册新用户（推荐）**

1. 运行你的 iOS 应用
2. 退出当前账户（如果已登录）
3. 注册 2-3 个新账户：
   ```
   账户1: test1@example.com / Test123456
   账户2: test2@example.com / Test123456
   ```
4. 为每个账户设置不同的显示名称

**选项 B: 在 Firebase Console 手动添加**

1. 进入 **Firestore Database**
2. 点击 **开始收集**
3. 集合 ID: `users`
4. 添加文档：
   ```
   文档 ID: [自动ID或用户UID]
   字段:
   - uid: "test_user_1"
   - email: "test1@example.com"
   - display_name: "测试用户1"
   - created_at: [Timestamp: 现在]
   - updated_at: [Timestamp: 现在]
   ```

#### 步骤 3: 验证数据

在 Firebase Console → Firestore Database 中：

1. 打开 `users` 集合
2. 确认看到至少 2 个用户文档
3. 每个文档必须包含：
   - ✅ `email` 字段
   - ✅ `display_name` 字段（⚠️ 最重要！）

## 🧪 测试

1. **运行应用**
   ```bash
   # 在 Xcode 中
   Product → Run (⌘R)
   ```

2. **登录一个账户**

3. **进入聊天页面**
   - 点击底部 **Messages** 标签

4. **测试搜索**
   - 点击右上角 **新建对话按钮**（铅笔图标）
   - 搜索框留空 → 应该看到所有其他用户
   - 输入用户名 → 应该能搜索到对应用户
   - 输入邮箱前缀 → 应该也能搜索到

## 📊 调试日志

在 Xcode Console 中查看日志：

```
成功的日志：
✅ Firebase initialized successfully
🔍 Searching for users with query: 'test'
✅ Found 2 users

失败的日志：
❌ Search error: Missing or insufficient permissions
→ 需要检查 Security Rules

❌ No users found
→ 需要添加测试用户数据
```

## 🐛 常见问题

### Q1: 搜索返回空结果

**解决方案**：
1. 确认 Firestore 中有用户数据
2. 检查 `display_name` 字段是否存在
3. 查看 Console 日志

### Q2: 权限错误

**错误**: `Missing or insufficient permissions`

**解决方案**：
1. 更新 Firestore Security Rules（见上面步骤1）
2. 确保已登录
3. 重新运行应用

### Q3: 索引错误

**错误**: `The query requires an index`

**解决方案**：
1. 点击错误日志中的链接（会自动跳转到 Firebase Console）
2. 点击 **创建索引**
3. 等待 2-5 分钟
4. 重试

## 📱 临时测试模式（仅开发用）

如果你想快速测试，可以临时设置宽松的规则：

```javascript
// ⚠️ 仅用于开发测试！生产环境不要用！
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**记得测试完改回安全规则！**

## ✅ 验证清单

完成以下检查确保一切正常：

- [ ] Firestore Security Rules 已更新
- [ ] 至少有 2 个测试用户在 `users` 集合中
- [ ] 每个用户都有 `display_name` 字段
- [ ] 应用可以成功登录
- [ ] 点击新建对话能看到用户列表
- [ ] 搜索功能正常工作

## 🎉 完成！

如果以上步骤都完成了，你的联系人搜索功能应该能正常工作了！

## 📚 更多信息

查看详细的排查指南：
- `CONTACTS_TROUBLESHOOTING.md` - 完整的问题排查文档

---

**需要帮助？** 检查 Xcode Console 的错误日志，并对照 `CONTACTS_TROUBLESHOOTING.md` 中的常见问题部分。

