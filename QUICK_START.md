# 🚀 Firebase 登录 - 快速开始

## ✅ 已完成的功能

### 1. 认证服务 (`AuthenticationService.swift`)
- ✅ Email/Password 登录和注册
- ✅ Google 登录
- ✅ Apple 登录  
- ✅ 电话号码登录
- ✅ 密码重置
- ✅ 退出登录
- ✅ 自动保存用户数据到 Firestore

### 2. 登录界面 (`FirebaseSignInView.swift`)
- ✅ 现代化 UI 设计
- ✅ Email/Password 表单
- ✅ 社交登录按钮
- ✅ 电话验证弹窗
- ✅ 错误处理和提示
- ✅ 注册/登录切换

### 3. 应用集成
- ✅ Firebase 初始化
- ✅ 认证状态监听
- ✅ 环境对象注入
- ✅ 退出登录功能（Profile 页面）

## ⚠️ 必须完成的配置

### 步骤 1: 下载 GoogleService-Info.plist

1. 访问 [Firebase Console](https://console.firebase.google.com/)
2. 选择你的项目（或创建新项目）
3. 添加 iOS 应用（Bundle ID: `com.szhang1992.Leago`）
4. 下载 `GoogleService-Info.plist`
5. **拖入 Xcode 项目的 `Leago/` 文件夹**
   - ✅ 勾选 "Copy items if needed"
   - ✅ 勾选 "Leago" target

### 步骤 2: 启用认证方法

在 Firebase Console → Authentication → Sign-in method 中启用：
- ✅ Email/Password
- ✅ Google
- ✅ Apple (需要额外配置 Xcode Capability)
- ✅ Phone (需要配置 APNs)

### 步骤 3: 配置 URL Schemes (Google 登录)

1. 打开 `GoogleService-Info.plist`
2. 找到 `REVERSED_CLIENT_ID` (类似 `com.googleusercontent.apps.xxx`)
3. 在 Xcode 中:
   - 项目设置 → Info → URL Types
   - 添加新的 URL Scheme，值为你的 `REVERSED_CLIENT_ID`

### 步骤 4: Apple 登录 Capability

1. 项目设置 → Signing & Capabilities
2. 点击 "+ Capability"
3. 添加 "Sign in with Apple"

### 步骤 5: 电话登录配置 (可选)

需要配置 APNs:
1. 在 Apple Developer 中创建 APNs 证书
2. 上传到 Firebase Console → Cloud Messaging

## 🎯 测试应用

### 测试 Email 登录
```
1. 运行应用
2. 点击 "Sign Up" 或 "Create Account"
3. 输入邮箱和密码
4. 注册成功后自动登录
```

### 测试 Google 登录
```
1. 点击 "Continue with Google"
2. 选择 Google 账户
3. 授权后自动登录
```

### 测试 Apple 登录
```
1. 点击 "Sign in with Apple" 黑色按钮
2. Face ID/Touch ID 验证
3. 选择信息分享选项
4. 登录成功
```

### 测试退出登录
```
1. 登录后进入 "About" 标签页
2. 滚动到最下方
3. 点击红色 "Sign Out" 按钮
4. 确认退出
```

## 📂 文件结构

```
Leago/
├── Modules/
│   ├── App/
│   │   └── LeagoApp.swift (✅ Firebase 初始化)
│   └── LGOLoginModule/
│       ├── Services/
│       │   └── AuthenticationService.swift (✅ 新增)
│       └── Views/
│           ├── SignInSignUpView.swift (✅ 更新)
│           └── FirebaseSignInView.swift (✅ 新增)
├── GoogleService-Info.plist (⚠️ 需要添加!)
├── FIREBASE_SETUP.md (📚 详细配置指南)
└── QUICK_START.md (📖 这个文件)
```

## 🔧 依赖项 (已添加)

- ✅ FirebaseAuth
- ✅ FirebaseFirestore
- ✅ FirebaseAnalytics
- ✅ GoogleSignIn

## 🐛 故障排除

### 问题: "No GoogleService-Info.plist found"
**解决**: 确保文件正确添加到项目，且在 Build Phases → Copy Bundle Resources 中

### 问题: Google 登录失败
**解决**: 检查 URL Schemes 是否配置了 `REVERSED_CLIENT_ID`

### 问题: Apple 登录按钮不显示
**解决**: 确保添加了 "Sign in with Apple" Capability

### 问题: 应用白屏
**解决**: 已修复！确保 `@EnvironmentObject` 正确注入

## 📝 下一步

### 立即可做:
1. ⚠️ **下载并添加 GoogleService-Info.plist**
2. ⚠️ **配置 URL Schemes**
3. ⚠️ **添加 Apple Sign In Capability**
4. ✅ 测试所有登录方式

### 未来改进:
1. 添加用户头像上传
2. 实现密码重置 UI
3. 添加邮箱验证
4. 用户资料编辑
5. 记住登录状态
6. 添加 Firebase Analytics 事件跟踪

## 📚 参考文档

详细配置指南: [FIREBASE_SETUP.md](./FIREBASE_SETUP.md)

---

**需要帮助？** 查看 FIREBASE_SETUP.md 获取详细说明！

