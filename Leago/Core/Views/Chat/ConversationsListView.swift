//
//  ConversationsListView.swift
//  Leago
//
//  对话列表视图
//

import SwiftUI

struct ConversationsListView: View {
    @StateObject private var viewModel = ConversationsViewModel()
    @State private var showNewConversation = false
    @State private var selectedConversationId: String?
    @State private var navigateToChat = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                SearchBar(text: $viewModel.searchText, placeholder: "Search users...")
                    .padding()
                
                if viewModel.isSearching {
                    // Search Results
                    searchResultsList
                } else {
                    // Conversations List
                    conversationsList
                }
            }
            .navigationTitle("Messages")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNewConversation = true }) {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showNewConversation) {
                NewConversationView { conversationId in
                    selectedConversationId = conversationId
                    navigateToChat = true
                }
            }
            .background(
                NavigationLink(
                    destination: destinationView,
                    isActive: $navigateToChat
                ) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
    
    // MARK: - Conversations List
    
    private var conversationsList: some View {
        Group {
            if viewModel.conversations.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(viewModel.conversations) { conversation in
                        ConversationRow(
                            conversation: conversation,
                            unreadCount: viewModel.getUnreadCount(for: conversation),
                            otherParticipant: viewModel.getOtherParticipant(from: conversation)
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedConversationId = conversation.id
                            navigateToChat = true
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.deleteConversation(conversation)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
    
    // MARK: - Search Results
    
    private var searchResultsList: some View {
        Group {
            if viewModel.searchResults.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text(viewModel.searchText.isEmpty ? "Search for users" : "No users found")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.searchResults) { user in
                    UserSearchRow(user: user)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            Task {
                                if let conversationId = await viewModel.startConversation(with: user) {
                                    selectedConversationId = conversationId
                                    navigateToChat = true
                                }
                            }
                        }
                }
                .listStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 64))
                .foregroundColor(.gray)
            
            Text("No Conversations")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Start a new conversation by tapping the compose button")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: { showNewConversation = true }) {
                Label("New Conversation", systemImage: "square.and.pencil")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Destination View
    
    @ViewBuilder
    private var destinationView: some View {
        if let conversationId = selectedConversationId {
            ChatDetailView(conversationId: conversationId)
        } else {
            EmptyView()
        }
    }
}

// MARK: - Conversation Row

struct ConversationRow: View {
    let conversation: Conversation
    let unreadCount: Int
    let otherParticipant: (name: String, photoURL: String?)?
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            if let photoURL = otherParticipant?.photoURL, let url = URL(string: photoURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    avatarPlaceholder
                }
                .frame(width: 56, height: 56)
                .clipShape(Circle())
            } else {
                avatarPlaceholder
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(otherParticipant?.name ?? "Unknown User")
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if let timestamp = conversation.lastMessageTimestamp {
                        Text(timestamp.timeAgo())
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack {
                    Text(conversation.lastMessage ?? "No messages yet")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    if unreadCount > 0 {
                        Text("\(unreadCount)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(Color.blue.opacity(0.2))
            Text(String(otherParticipant?.name.prefix(1).uppercased() ?? "?"))
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
        .frame(width: 56, height: 56)
    }
}

// MARK: - User Search Row

struct UserSearchRow: View {
    let user: UserProfile
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            if let photoURL = user.photoURL, let url = URL(string: photoURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    avatarPlaceholder
                }
                .frame(width: 48, height: 48)
                .clipShape(Circle())
            } else {
                avatarPlaceholder
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.displayName)
                    .font(.headline)
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
    
    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(Color.gray.opacity(0.2))
            Text(String(user.displayName.prefix(1).uppercased()))
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.gray)
        }
        .frame(width: 48, height: 48)
    }
}

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Date Extension

extension Date {
    func timeAgo() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

#Preview {
    ConversationsListView()
}

