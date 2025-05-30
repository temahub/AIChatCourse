//
//  ChatVIew.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import SwiftUI

struct ChatVIew: View {
  @Environment(UserManager.self) private var userManager
  @Environment(AuthManager.self) private var authManager
  @Environment(AvatarManager.self) private var avatarManager
  @Environment(AIManager.self) private var aiManager
  @Environment(ChatManager.self) private var chatManager
  @Environment(\.dismiss) private var dismiss
  
  @State private var chatMessages: [ChatMessageModel] = []
  @State private var avatar: AvatarModel?
  @State private var currentUser: UserModel?
  @State var chat: ChatModel?
  
  @State private var chatListenerTask: Task<Void, Never>?
  
  @State private var textFieldText: String = ""
  @State private var scrollPosition: String?
  @State private var currentUserProfileColor: Color = .accent
  
  @State private var showAlert: AnyAppAlert?
  @State private var showChatSettings: AnyAppAlert?
  @State private var showProfileModal: Bool = false
  @State private var isGeneratingResponse: Bool = false
  
  var avatarId: String = AvatarModel.mock.id
  
  var body: some View {
    VStack(spacing: 0) {
      scrollViewSection
      textFieldSection
    }
    .navigationBarTitleDisplayMode(.inline)
    .navigationTitle(avatar?.name ?? "")
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        HStack {
          if isGeneratingResponse {
            ProgressView()
          }
          
          Image(systemName: "ellipsis")
            .padding(8)
            .anyButton {
              onChatSettingsPressed()
            }
        }
      }
    }
    .showCustomAlert(type: .confirmationDialog, alert: $showChatSettings)
    .showCustomAlert(alert: $showAlert)
    .showModal(showModal: $showProfileModal) {
      if let avatar {
        profileModal(avatar: avatar)
      }
    }
    .task {
      await loadAvatar()
    }
    .task {
      await loadChat()
      await listenForChatMessages()
    }
    .onAppear {
      loadCurrentUser()
    }
  }
  
  private var scrollViewSection: some View {
    ScrollView {
      LazyVStack(spacing: 24) {
        ForEach(chatMessages) { message in
          if messageIsDelayed(message: message) {
            timestampView(date: message.dateCreatedCalculated)
          }
          
          let isCurrentUser = message.authorID == authManager.auth?.uid
          ChatBubbleViewBuilder(
            message: message,
            isCurrentUser: isCurrentUser,
            currentUserProfileColor: currentUserProfileColor,
            imageName: isCurrentUser ? nil : avatar?.profileImageName,
            onImgaePressed: onAvatarImagePressed
          )
//          .id(message.id)
          .onAppear {
            onMessageDidAppear(message: message)
          }
        }
      }
      .frame(maxWidth: .infinity)
      .padding(8)
      /// for iOS versions below 17
      .rotationEffect(.degrees(180))
    }
    /// for iOS versions below 17
    .rotationEffect(.degrees(180))
    .scrollPosition(id: $scrollPosition, anchor: .center)
    .animation(.default, value: chatMessages.count)
    .animation(.default, value: scrollPosition)
    //
    // for iOS 17+, but issues with animations
//    .defaultScrollAnchor(.bottom)
//    .scrollPosition(id: $scrollPosition)
  }
  
  private func onMessageDidAppear(message: ChatMessageModel) {
    Task {
      do {
        let uid = try authManager.getAuthId()
        let chatId = try getChatId()
        
        guard !message.hasBeenSeenBy(userID: uid) else {
          return
        }
        
        try await chatManager.markChatMessageAsSeen(chatId: chatId, messageId: message.id, userId: uid)
      } catch {
        print("Failed to mark message as seen: \(error)")
      }
    }
  }
  
  private var textFieldSection: some View {
    TextField("Say something...", text: $textFieldText)
      .keyboardType(.alphabet)
      .autocorrectionDisabled()
      .padding(12)
      .padding(.trailing, 60)
      .overlay(
        Image(systemName: "arrow.up.circle.fill")
          .font(.system(size: 32))
          .padding(.trailing, 4)
          .foregroundStyle(.accent)
          .anyButton(.plain, action: {
            onSendMessagePressed()
          })
          .disabled(textFieldText.isEmpty)
        , alignment: .trailing
      )
      .background(
        ZStack {
          RoundedRectangle(cornerRadius: 100)
            .fill(.background)
          
          RoundedRectangle(cornerRadius: 100)
            .fill(.background)
            .stroke(.gray.opacity(0.3), lineWidth: 1)
        }
      )
      .padding(.horizontal, 12)
      .padding(.vertical, 6)
      .background(Color(uiColor: .secondarySystemBackground))
  }
  
  private func messageIsDelayed(message: ChatMessageModel) -> Bool {
    let currentMessageDate = message.dateCreatedCalculated
    
    guard let index = chatMessages.firstIndex(where: { $0.id == message.id }),
          chatMessages.indices.contains(index - 1)
    else {
      return false
    }
    
    let previousMessageDate = chatMessages[index - 1].dateCreatedCalculated
    let timeDiff = currentMessageDate.timeIntervalSince(previousMessageDate)
    
    // Threshold = 60 seconds * 45 minutes
    let threshold: TimeInterval = 60 * 45
    
    return timeDiff > threshold
  }
  
  private func timestampView(date: Date) -> some View {
    HStack(spacing: 0) {
      Text(date.formatted(date: .abbreviated, time: .omitted))
      Text(" ‣ ")
      Text(date.formatted(date: .omitted, time: .shortened))
    }
    .foregroundStyle(.secondary)
    .font(.callout)
  }
  
  private func loadCurrentUser() {
    currentUser = userManager.currentUser
    currentUserProfileColor = currentUser?.profileColorCalculated ?? .accent
  }
  
  private func loadAvatar() async {
    do {
      let avatar = try await avatarManager.getAvatar(id: avatarId)
      self.avatar = avatar
      
      try? await avatarManager.addRecentAvatar(avatar: avatar)
    } catch {
      print("Error loading avatar: \(error)")
    }
  }
  
  private func loadChat() async {
    do {
      let uid = try authManager.getAuthId()
      chat = try await chatManager.getChat(userId: uid, avatarId: avatarId)
    } catch {
      print("Error loading chat.")
    }
  }
  
  private func getChatId() throws -> String {
    guard let chat else {
      throw ChatViewError.noChat
    }
    
    return chat.id
  }
  
  private func listenForChatMessages() async {
    chatListenerTask?.cancel()
    chatListenerTask = Task {
      do {
        let chatId = try getChatId()
        
        for try await value in chatManager.streamChatMessages(chatId: chatId) {
          chatMessages = value.sortedByKeyPath(keyPath: \.dateCreatedCalculated, ascending: true)
          scrollPosition = chatMessages.last?.id
        }
        
      } catch {
        print("Error to attach stream chat messages.")
      }
    }
  }
  
  private func profileModal(avatar: AvatarModel) -> some View {
    ProfileModalView(
      imageName: avatar.profileImageName,
      title: avatar.name,
      subtitle: avatar.characterOption?.rawValue.capitalized,
      headline: avatar.characterDescription,
      onXMarkPressed: {
        showProfileModal = false
      }
    )
    .padding(40)
    .transition(.slide)
  }
  
  private func onSendMessagePressed() {
    guard !textFieldText.isEmpty else { return }
    let content = textFieldText
    
    Task {
      do {
        // Get userId
        let uid = try authManager.getAuthId()
        // Validate TextField text
        try TextValidationHelper.checkIfTextIsValid(text: content)
        
        // If chat is nil, create a new chat
        if chat == nil {
          chat = try await createNewChat(uid: uid)
        }
        
        // If there are now chat, throw error (should never happen)
        guard let chat else {
          throw ChatViewError.noChat
        }
        
        // Create User chat
        let newChatMessage = AIChatModel(role: .user, message: content)
        let message = ChatMessageModel.newUserMessage(
          chatId: chat.id,
          userId: uid,
          message: newChatMessage
        )
        
        // Upload User chat
        try await chatManager.addChatMessage(chatId: chat.id, message: message)
        textFieldText = ""
        
        // Generate AI response
        isGeneratingResponse = true
        var aiChats = chatMessages.compactMap({ $0.content })
        
        if let avatarDescription = avatar?.characterDescription {
          let systemMessage = AIChatModel(
            role: .system,
            message: "You are a \(avatarDescription) with the intelligence of an AI. We are having a VERY casual conversation. You are my friend."
          )
          aiChats.insert(systemMessage, at: 0)
        }
        
        let response = try await aiManager.generateText(chats: aiChats)
        
        // Create AI chat
        let newAIMessage = ChatMessageModel.newAIMessage(
          chatId: chat.id,
          avatarId: avatarId,
          message: response
        )
        
        // Upload AI chat
        try await chatManager.addChatMessage(chatId: chat.id, message: newAIMessage)
        
      } catch {
        showAlert = AnyAppAlert(error: error)
      }
      
      isGeneratingResponse = false
    }
  }
  
  enum ChatViewError: Error {
    case noChat
  }
  
  private func createNewChat(uid: String) async throws -> ChatModel {
    let newChat = ChatModel.new(userId: uid, avatarId: avatarId)
    try await chatManager.createNewChat(chat: newChat)
    
    defer {
      Task {
        await listenForChatMessages()
      }
    }
    
    return newChat
  }
  
  private func onChatSettingsPressed() {
    showChatSettings = AnyAppAlert(
      title: "",
      subtitle: "What would you like to do?",
      buttons: {
        AnyView(
          Group {
            Button("Report User / Chat", role: .destructive) {
              onReportChatPressed()
            }
            Button("Delete Chat", role: .destructive) {
              onDeleteChatPressed()
            }
          }
        )
      }
    )
  }
  
  private func onReportChatPressed() {
    Task {
      do {
        let uid = try authManager.getAuthId()
        let chatId = try getChatId()
        try await chatManager.reportChat(chatId: chatId, userId: uid)
        
        showAlert = AnyAppAlert(
          title: "🚨 Reported 🚨",
          subtitle: "We will review the chat shortly.\nYou may leave this chat at any time.\nThanks for bringing this to our attention."
        )
      } catch {
        showAlert = AnyAppAlert(
          title: "Something went wrong.",
          subtitle: "Please check your Internet connection and try again."
        )
      }
    }
  }
  
  private func onDeleteChatPressed() {
    Task {
      do {
        let chatId = try getChatId()
        try await chatManager.deleteChat(chatId: chatId)
        
        dismiss()
      } catch {
        showAlert = AnyAppAlert(
          title: "Something went wrong.",
          subtitle: "Please check your Internet connection and try again."
        )
      }
    }
  }
  
  private func onAvatarImagePressed() {
    showProfileModal = true
  }
}

#Preview("Working chat") {
  NavigationStack {
    ChatVIew()
      .environment(AuthManager(service: MockAuthService()))
      .environment(AvatarManager(remote: MockAvatarService()))
      .environment(AIManager(service: MockAIService()))
      .environment(ChatManager(service: MockChatService()))
      .environment(UserManager(services: MockUserServices()))
  }
}

#Preview("Slow AI response") {
  NavigationStack {
    ChatVIew()
      .environment(AuthManager(service: MockAuthService()))
      .environment(AvatarManager(remote: MockAvatarService()))
      .environment(AIManager(service: MockAIService(delay: 5)))
      .environment(ChatManager(service: MockChatService()))
      .environment(UserManager(services: MockUserServices()))
  }
}

#Preview("Failed AI generation") {
  NavigationStack {
    ChatVIew()
      .environment(AIManager(service: MockAIService(delay: 2, showError: true)))
      .previewEnvironment()
  }
}
