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
  @Environment(LogManager.self) private var logManager
  @Environment(PurchaseManager.self) private var purchaseManager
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
  @State private var showPaywall: Bool = false
  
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
    .screenAppearAnalytics(name: "ChatView")
    .showCustomAlert(type: .confirmationDialog, alert: $showChatSettings)
    .showCustomAlert(alert: $showAlert)
    .showModal(showModal: $showProfileModal) {
      if let avatar {
        profileModal(avatar: avatar)
      }
    }
    .sheet(isPresented: $showPaywall, content: {
      PaywallView()
    })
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
        logManager.trackEvent(event: Event.messageSeenFail(error: error))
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
    .lineLimit(1)
    .minimumScaleFactor(0.3)
  }
  
  private func loadCurrentUser() {
    currentUser = userManager.currentUser
    currentUserProfileColor = currentUser?.profileColorCalculated ?? .accent
  }
  
  private func loadAvatar() async {
    logManager.trackEvent(event: Event.loadAvatarStart)
    do {
      let avatar = try await avatarManager.getAvatar(id: avatarId)
      self.avatar = avatar
      logManager.trackEvent(event: Event.loadAvatarSuccess(avatar: avatar))
      
      try? await avatarManager.addRecentAvatar(avatar: avatar)
    } catch {
      logManager.trackEvent(event: Event.loadAvatarFail(error: error))
    }
  }
  
  private func loadChat() async {
    logManager.trackEvent(event: Event.loadChatStart)
    do {
      let uid = try authManager.getAuthId()
      chat = try await chatManager.getChat(userId: uid, avatarId: avatarId)
      logManager.trackEvent(event: Event.loadChatSuccess(chat: chat))
    } catch {
      logManager.trackEvent(event: Event.loadChatFail(error: error))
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
      logManager.trackEvent(event: Event.loadMessagesStart)
      do {
        let chatId = try getChatId()
        
        for try await value in chatManager.streamChatMessages(chatId: chatId) {
          chatMessages = value.sortedByKeyPath(keyPath: \.dateCreatedCalculated, ascending: true)
          scrollPosition = chatMessages.last?.id
        }
        
      } catch {
        logManager.trackEvent(event: Event.loadMessagesFail(error: error))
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
    logManager.trackEvent(event: Event.sendMessageStart(chat: chat, avatar: avatar))
    
    Task {
      do {
        // Show Paywall if needed
        // User is NOT Premium
        // Chat has >= 3 messages
        let isPremium = purchaseManager.entitlements.hasActiveEntitlement
        if !isPremium && chatMessages.count >= 3 {
          showPaywall = true
          return
        }
        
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
        logManager.trackEvent(event: Event.sendMessageSent(chat: chat, avatar: avatar, message: message))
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
        logManager.trackEvent(event: Event.sendMessageResponse(chat: chat, avatar: avatar, message: newAIMessage))
        
        // Upload AI chat
        try await chatManager.addChatMessage(chatId: chat.id, message: newAIMessage)
        logManager.trackEvent(event: Event.sendMessageResponseSent(chat: chat, avatar: avatar, message: newAIMessage))
      } catch {
        showAlert = AnyAppAlert(error: error)
        logManager.trackEvent(event: Event.sendMessageFail(error: error))
      }
      
      isGeneratingResponse = false
    }
  }
  
  enum ChatViewError: Error {
    case noChat
  }
  
  private func createNewChat(uid: String) async throws -> ChatModel {
    logManager.trackEvent(event: Event.createChatStart)
    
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
    logManager.trackEvent(event: Event.chatSettingsPressed)
    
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
    logManager.trackEvent(event: Event.reportChatStart)
    
    Task {
      do {
        let uid = try authManager.getAuthId()
        let chatId = try getChatId()
        try await chatManager.reportChat(chatId: chatId, userId: uid)
        logManager.trackEvent(event: Event.reportChatSuccess)
        
        showAlert = AnyAppAlert(
          title: "🚨 Reported 🚨",
          subtitle: "We will review the chat shortly.\nYou may leave this chat at any time.\nThanks for bringing this to our attention."
        )
      } catch {
        logManager.trackEvent(event: Event.reportChatFail(error: error))
        showAlert = AnyAppAlert(
          title: "Something went wrong.",
          subtitle: "Please check your Internet connection and try again."
        )
      }
    }
  }
  
  private func onDeleteChatPressed() {
    logManager.trackEvent(event: Event.deleteChatStart)
    
    Task {
      do {
        let chatId = try getChatId()
        try await chatManager.deleteChat(chatId: chatId)
        logManager.trackEvent(event: Event.deleteChatSuccess)
        
        dismiss()
      } catch {
        logManager.trackEvent(event: Event.deleteChatFail(error: error))
        showAlert = AnyAppAlert(
          title: "Something went wrong.",
          subtitle: "Please check your Internet connection and try again."
        )
      }
    }
  }
  
  private func onAvatarImagePressed() {
    logManager.trackEvent(event: Event.avatarImagePressed(avatar: avatar))
    showProfileModal = true
  }
}

extension ChatVIew {
  private enum Event: LoggableEvent {
    case loadAvatarStart
    case loadAvatarSuccess(avatar: AvatarModel?)
    case loadAvatarFail(error: Error)
    
    case loadChatStart
    case loadChatSuccess(chat: ChatModel?)
    case loadChatFail(error: Error )
    
    case loadMessagesStart
    case loadMessagesFail(error: Error)
    
    case messageSeenFail(error: Error)
    
    case sendMessageStart(chat: ChatModel?, avatar: AvatarModel?)
    case sendMessagePaywall(chat: ChatModel?, avatar: AvatarModel?)
    case sendMessageFail(error: Error)
    case sendMessageSent(chat: ChatModel?, avatar: AvatarModel?, message: ChatMessageModel)
    case sendMessageResponse(chat: ChatModel?, avatar: AvatarModel?, message: ChatMessageModel)
    case sendMessageResponseSent(chat: ChatModel?, avatar: AvatarModel?, message: ChatMessageModel)
    
    case createChatStart
    
    case chatSettingsPressed
    
    case reportChatStart
    case reportChatSuccess
    case reportChatFail(error: Error)
    
    case deleteChatStart
    case deleteChatSuccess
    case deleteChatFail(error: Error)
    
    case avatarImagePressed(avatar: AvatarModel?)
    
    var eventName: String {
      switch self {
      case .loadAvatarStart:          return "ChatView_LoadAvatr_Start"
      case .loadAvatarSuccess:        return "ChatView_LoadAvatr_Success"
      case .loadAvatarFail:           return "ChatView_LoadAvatr_Fail"
        
      case .loadChatStart:            return "ChatView_LoadChat_Start"
      case .loadChatSuccess:          return "ChatView_LoadChat_Success"
      case .loadChatFail:             return "ChatView_LoadChat_Fail"
        
      case .loadMessagesStart:        return "ChatView_LoadMessages_Start"
      case .loadMessagesFail:         return "ChatView_LoadMessages_Fail"
        
      case .messageSeenFail:          return "ChatView_MessageSeen_Fail"
        
      case .sendMessageStart:         return "ChatView_SendMessage_Start"
      case .sendMessagePaywall:       return "ChatView_SendMessage_Paywall"
      case .sendMessageFail:          return "ChatView_SendMessage_Fail"
      case .sendMessageSent:          return "ChatView_SendMessage_Sent"
      case .sendMessageResponse:      return "ChatView_SendMessage_Response"
      case .sendMessageResponseSent:  return "ChatView_SendMessage_ResponseSent"
        
      case .createChatStart:          return "ChatView_CreateChat_Start"
        
      case .chatSettingsPressed:      return "ChatView_ChatSettings_Pressed"
        
      case .reportChatStart:          return "ChatView_ReportChat_Start"
      case .reportChatSuccess:        return "ChatView_ReportChat_Success"
      case .reportChatFail:           return "ChatView_ReportChat_Fail"
        
      case .deleteChatStart:          return "ChatView_DeleteChat_Start"
      case .deleteChatSuccess:        return "ChatView_DeleteChat_Success"
      case .deleteChatFail:           return "ChatView_DeleteChat_Fail"
        
      case .avatarImagePressed:       return "ChatView_AvatarImage_Pressed"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .loadAvatarSuccess(avatar: let avatar), .avatarImagePressed(avatar: let avatar):
        return avatar?.eventParameters
      case .loadChatSuccess(chat: let chat):
        return chat?.eventParameters
      case .sendMessageStart(chat: let chat, avatar: let avatar), .sendMessagePaywall(chat: let chat, avatar: let avatar):
        var dict = chat?.eventParameters ?? [:]
        dict.merge(avatar?.eventParameters)
        return dict
        
      case .sendMessageSent(chat: let chat, avatar: let avatar, message: let message), .sendMessageResponse(chat: let chat, avatar: let avatar, message: let message), .sendMessageResponseSent(chat: let chat, avatar: let avatar, message: let message):
        var dict = chat?.eventParameters ?? [:]
        dict.merge(avatar?.eventParameters)
        dict.merge(message.eventParameters)
        return dict
        
      case .loadAvatarFail(error: let error), .loadChatFail(error: let error), .loadMessagesFail(error: let error), .messageSeenFail(error: let error), .sendMessageFail(error: let error), .reportChatFail(error: let error), .deleteChatFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .loadAvatarFail, .messageSeenFail, .reportChatFail, .deleteChatFail:
        return .severe
      case .loadChatFail, .sendMessageFail, .loadMessagesFail:
        return .warning
      default:
        return .analytic
      }
    }
  }
}

#Preview("Working chat - NOT Premium") {
  NavigationStack {
    ChatVIew()
      .environment(AuthManager(service: MockAuthService()))
      .environment(AvatarManager(remote: MockAvatarService()))
      .environment(AIManager(service: MockAIService()))
      .environment(ChatManager(service: MockChatService()))
      .environment(UserManager(services: MockUserServices()))
      .previewEnvironment()
  }
}

#Preview("Working chat - Premium") {
  NavigationStack {
    ChatVIew()
      .environment(AuthManager(service: MockAuthService()))
      .environment(AvatarManager(remote: MockAvatarService()))
      .environment(AIManager(service: MockAIService()))
      .environment(ChatManager(service: MockChatService()))
      .environment(UserManager(services: MockUserServices()))
      .environment(PurchaseManager(service: MockPurchaseService(activeEntitlements: [.mock])))
      .previewEnvironment()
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
      .previewEnvironment()
  }
}

#Preview("Failed AI generation") {
  NavigationStack {
    ChatVIew()
      .environment(AIManager(service: MockAIService(delay: 2, showError: true)))
      .previewEnvironment()
  }
}
