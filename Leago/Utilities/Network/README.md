# 网络层使用指南

## 📚 架构概览

```
Leago/
├── Core/Models/
│   ├── Network/
│   │   └── NetworkModels.swift      # 基础网络模型
│   └── API/
│       └── APIModels.swift          # API数据模型
├── Services/
│   └── API/
│       └── APIService.swift         # API服务层
└── Utilities/
    └── Network/
        └── HTTPClient.swift         # HTTP客户端
```

## 🚀 快速开始

### 1. 基本GET请求

```swift
import SwiftUI

struct MyView: View {
    @StateObject private var apiService = APIService.shared
    @State private var data: [MyModel] = []
    
    var body: some View {
        List(data) { item in
            Text(item.name)
        }
        .task {
            await loadData()
        }
    }
    
    private func loadData() async {
        do {
            data = try await apiService.getData()
        } catch {
            apiService.handleError(error)
        }
    }
}
```

### 2. POST请求

```swift
private func createItem() async {
    do {
        let request = CreateItemRequest(
            title: "New Item",
            description: "Description"
        )
        
        let newItem = try await apiService.createItem(data: request)
        items.append(newItem)
    } catch {
        apiService.handleError(error)
    }
}
```

### 3. 使用HTTPClient直接调用

```swift
let client = HTTPClient.shared

// GET
let users: [User] = try await client.get(
    path: "/api/v1/users",
    requiresAuth: true
)

// POST
let newUser: User = try await client.post(
    path: "/api/v1/users",
    body: CreateUserRequest(name: "John"),
    requiresAuth: true
)

// PUT
let updated: User = try await client.put(
    path: "/api/v1/users/123",
    body: UpdateUserRequest(name: "Jane"),
    requiresAuth: true
)

// DELETE
let response: SuccessResponse = try await client.delete(
    path: "/api/v1/users/123",
    requiresAuth: true
)
```

## 📝 添加新的API端点

### 步骤 1: 定义数据模型 (APIModels.swift)

```swift
struct MyDataModel: Codable, Identifiable {
    let id: String
    let name: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case createdAt = "created_at"
    }
}

struct CreateMyDataRequest: Codable {
    let name: String
}
```

### 步骤 2: 在APIService中添加方法

```swift
// 在 APIService.swift 中添加

// MARK: - My Data API

/// 获取数据列表
func getMyData() async throws -> [MyDataModel] {
    try await refreshAuthToken()
    return try await httpClient.get(
        path: "/api/v1/mydata",
        requiresAuth: true
    )
}

/// 创建新数据
func createMyData(data: CreateMyDataRequest) async throws -> MyDataModel {
    try await refreshAuthToken()
    return try await httpClient.post(
        path: "/api/v1/mydata",
        body: data,
        requiresAuth: true
    )
}
```

### 步骤 3: 在视图中使用

```swift
struct MyDataView: View {
    @StateObject private var apiService = APIService.shared
    @State private var items: [MyDataModel] = []
    
    var body: some View {
        List(items) { item in
            Text(item.name)
        }
        .task {
            await loadItems()
        }
    }
    
    private func loadItems() async {
        do {
            items = try await apiService.getMyData()
        } catch {
            apiService.handleError(error)
        }
    }
}
```

## 🔐 认证

网络层自动集成Firebase认证：

- 所有标记为 `requiresAuth: true` 的请求会自动添加Bearer token
- Token从Firebase Auth获取并自动刷新
- 如果用户未登录，会抛出 `APIError.unauthorized`

## ⚙️ 配置

### 修改Base URL

在 `HTTPClient.swift` 中修改：

```swift
private var baseURL: String {
    #if DEBUG
    return "https://api-dev.leago.com" // 开发环境
    #else
    return "https://api.leago.com" // 生产环境
    #endif
}
```

### 超时设置

```swift
configuration.timeoutIntervalForRequest = 30  // 请求超时 30秒
configuration.timeoutIntervalForResource = 300 // 资源超时 5分钟
```

## 🎯 错误处理

### 标准错误类型

```swift
enum APIError: LocalizedError {
    case invalidURL           // URL格式错误
    case invalidResponse      // 响应格式错误
    case noData              // 无数据返回
    case decodingError       // JSON解析错误
    case serverError         // 服务器错误 (4xx, 5xx)
    case networkError        // 网络错误
    case unauthorized        // 401 未授权
    case forbidden           // 403 禁止访问
    case notFound            // 404 未找到
}
```

### 统一错误处理

```swift
do {
    let data = try await apiService.getData()
    // 处理成功
} catch {
    // APIService会自动设置errorMessage
    // 可以在UI中显示: apiService.errorMessage
    apiService.handleError(error)
}
```

## 📦 响应包装

### 标准API响应

```swift
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let statusCode: Int?
}
```

### 分页响应

```swift
struct PaginatedResponse<T: Codable>: Codable {
    let data: [T]
    let page: Int
    let pageSize: Int
    let totalPages: Int
    let totalCount: Int
}
```

## 🔄 与Firebase集成

### 获取Firebase Token

```swift
func refreshAuthToken() async throws {
    let token = try await getFirebaseToken()
    UserDefaults.standard.set(token, forKey: "auth_token")
}
```

### 在请求中使用

Token会自动添加到请求头：

```
Authorization: Bearer <firebase-id-token>
```

## 📊 监控和日志

### 启用网络日志

在 `HTTPClient.swift` 中添加日志：

```swift
private func buildURLRequest(from request: APIRequest) throws -> URLRequest {
    // ... 现有代码 ...
    
    #if DEBUG
    print("🌐 Request: \(urlRequest.httpMethod!) \(urlRequest.url!)")
    print("📤 Headers: \(urlRequest.allHTTPHeaderFields ?? [:])")
    if let body = urlRequest.httpBody {
        print("📦 Body: \(String(data: body, encoding: .utf8) ?? "")")
    }
    #endif
    
    return urlRequest
}
```

## 🧪 测试

查看 `APIExampleView.swift` 获取完整的使用示例：

```swift
// 用户资料
await apiService.getUserProfile(userId: "123")

// 评估列表
await apiService.getAssessments(page: 1, pageSize: 20)

// 创建案例
await apiService.createCase(data: request)

// 聊天消息
await apiService.sendChatMessage(message: message)
```

## 📝 最佳实践

1. **使用 async/await** - 所有网络请求都是异步的
2. **错误处理** - 始终使用 try-catch 处理错误
3. **Loading状态** - 使用 `@State` 管理loading状态
4. **刷新token** - 重要请求前调用 `refreshAuthToken()`
5. **类型安全** - 定义强类型的Request和Response模型
6. **环境配置** - 使用编译标志区分开发/生产环境

## 🎨 示例项目

完整的API调用示例在：
- `Core/Views/Examples/APIExampleView.swift`

运行示例：
1. 在Xcode中打开 `APIExampleView.swift`
2. 将其添加到导航或TabView中
3. 确保Firebase已配置并用户已登录
4. 测试各种API调用

---

**需要帮助？** 查看 `APIExampleView.swift` 获取实际使用案例！

