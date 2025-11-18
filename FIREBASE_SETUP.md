# Firebase 配置指南

## 📝 必需步骤

### 1. 创建 Firebase 项目

1. 访问 [Firebase Console](https://console.firebase.google.com/)
2. 点击 "添加项目" 或 "Create a project"
3. 输入项目名称: `Leago`
4. 选择是否启用 Google Analytics（建议启用）
5. 点击创建项目

### 2. 添加 iOS 应用

1. 在 Firebase 项目中，点击 iOS 图标
2. 填写信息：
   - **Bundle ID**: `com.szhang1992.Leago` (或你的实际 Bundle ID)
   - **App nickname**: Leago
   - **App Store ID**: (可选)
3. 点击 "注册应用"

### 3. 下载配置文件 ⚠️ **重要**

1. 下载 `GoogleService-Info.plist` 文件
2. **将文件拖入 Xcode 项目根目录**
   - 位置: `Leago/` 文件夹（和 Assets.xcassets 同级）
   - ✅ 确保勾选 "Copy items if needed"
   - ✅ 确保勾选 "Leago" target

### 4. 启用身份验证方法

在 Firebase Console 中：

#### Email/Password 登录
1. 左侧菜单 → **Authentication** → **Sign-in method**
2. 点击 **Email/Password**
3. 启用 "Email/Password" 和 "Email link"
4. 保存

#### Google 登录
1. 在 Sign-in method 中点击 **Google**
2. 启用开关
3. 选择项目支持邮箱
4. 保存

#### Apple 登录
1. 点击 **Apple**
2. 启用开关
3. **在 Xcode 中启用 Sign in with Apple Capability:**
   - 选择项目 → Target "Leago" → **Signing & Capabilities**
   - 点击 "+ Capability"
   - 搜索并添加 "Sign in with Apple"

#### 电话号码登录
1. 点击 **Phone**
2. 启用开关
3. **配置 APNs (Apple Push Notification service):**
   - 需要 Apple Developer Account
   - 生成 APNs 证书或密钥
   - 上传到 Firebase Console 的 Cloud Messaging 设置

### 5. 配置 URL Schemes (Google 登录必需)

1. 打开 `GoogleService-Info.plist`
2. 找到 `REVERSED_CLIENT_ID` 的值（类似 `com.googleusercontent.apps.xxx`）
3. 在 Xcode 中:
   - 选择项目 → Target "Leago" → **Info**
   - 展开 **URL Types**
   - 添加新的 URL Scheme:
     - **Identifier**: `com.googleusercontent.apps`
     - **URL Schemes**: 粘贴你的 `REVERSED_CLIENT_ID` 值

### 6. Firestore Database (可选)

如果需要存储用户数据:

1. 左侧菜单 → **Firestore Database**
2. 点击 "创建数据库"
3. 选择模式:
   - **测试模式**: 开发时使用（30天）
   - **生产模式**: 需要配置安全规则
4. 选择区域（建议: `us-central1`）
5. 点击启用

#### 推荐的安全规则

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Chat messages
    match /chats/{chatId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 🔐 Info.plist 配置

在 `Info.plist` 中添加以下内容（如果还没有）:

```xml
<!-- Google Sign In -->
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>YOUR-REVERSED-CLIENT-ID</string>
        </array>
    </dict>
</array>

<!-- Apple Sign In -->
<key>AppleSignInCapability</key>
<string>Sign in with Apple</string>
```

## 📱 测试登录功能

### Email/Password
1. 运行应用
2. 点击 "Create Account" 或 "Sign Up"
3. 输入邮箱和密码
4. 应该能够成功注册和登录

### Google 登录
1. 点击 "Continue with Google"
2. 选择 Google 账户
3. 授权后自动登录

### Apple 登录
1. 点击 "Sign in with Apple" 按钮
2. 使用 Face ID/Touch ID 或密码验证
3. 选择分享信息选项
4. 登录成功

### 电话号码登录
1. 点击 "Continue with Phone"
2. 输入手机号码（格式: +1234567890）
3. 接收验证码
4. 输入验证码完成登录

## ⚠️ 常见问题

### 1. "No GoogleService-Info.plist found"
- 确保文件已正确添加到项目
- 检查 Build Phases → Copy Bundle Resources 中是否包含该文件

### 2. Google 登录失败
- 检查 URL Schemes 是否配置正确
- 确认使用的是 `REVERSED_CLIENT_ID` 而不是 `CLIENT_ID`

### 3. Apple 登录不可用
- 确保已添加 "Sign in with Apple" Capability
- 检查 Bundle ID 是否匹配

### 4. 电话号码登录失败
- 确保已配置 APNs
- 检查是否启用了 Phone Authentication

## 🚀 下一步

完成配置后:

1. **测试所有登录方法**
2. **配置 Firestore 安全规则**
3. **添加用户资料管理**
4. **实现退出登录功能**
5. **添加密码重置功能**

## 📚 参考文档

- [Firebase iOS SDK](https://firebase.google.com/docs/ios/setup)
- [Firebase Authentication](https://firebase.google.com/docs/auth/ios/start)
- [Google Sign-In](https://firebase.google.com/docs/auth/ios/google-signin)
- [Apple Sign-In](https://firebase.google.com/docs/auth/ios/apple)
- [Phone Authentication](https://firebase.google.com/docs/auth/ios/phone-auth)

