//
//  ChatsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ChatsView: View {
  @Environment(AuthManager.self) private var authManager
  @Environment(AvatarManager.self) private var avatarManager
  @Environment(ChatManager.self) private var chatManager
  @Environment(LogManager.self) private var logManager
  
  @State private var chats: [ChatModel] = []
  @State private var recentAvatars: [AvatarModel] = []
  @State private var path: [NavigationPathOption] = []
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
        if !recentAvatars.isEmpty {
          recentsSection
        }
        
        chatsSection
      }
      .navigationTitle("Chats")
      .listStyle(.plain)
      .navigationDestinationForCoreModul(path: $path)
      .screenAppearAnalytics(name: "ChatsView")
      .onAppear {
        loadRecentAvatars()
      }
      .task {
        await loadChats()
      }
    }
  }
  
  private var recentsSection: some View {
    Section {
      ScrollView(.horizontal, showsIndicators: false) {
        LazyHStack(spacing: 12) {
          ForEach(recentAvatars) { avatar in
            if let imageName = avatar.profileImageName {
              VStack(spacing: 8) {
                ImageLoaderView(urlString: imageName)
                  .aspectRatio(1, contentMode: .fit)
                  .clipShape(Circle())
                  .frame(minHeight: 70)
                
                Text(avatar.name ?? "")
                  .font(.caption)
                  .foregroundStyle(.secondary)
                  .lineLimit(1)
              }
              .anyButton {
                onAvatarPressed(avatar: avatar)
              }
            }
          }
        }
        .padding(.top, 12)
      }
      .frame(height: 120)
      .listRowSeparator(.hidden)
      .removeListRowFormatting()
    } header: {
      Text("Recents")
    }
  }
  
  private var chatsSection: some View {
    Section {
      if chats.isEmpty {
        Text("Your chats will apear here!")
          .foregroundStyle(.secondary)
          .font(.title3)
          .frame(maxWidth: .infinity)
          .padding(.top, 40)
          .padding(.horizontal)
          .multilineTextAlignment(.center)
          .listRowSeparator(.hidden)
          .removeListRowFormatting()
      } else {
        ForEach(chats.indices, id: \.self) { index in
          let chat = chats[index]
          ChatRowCellViewBuilder(
            currentUserId: authManager.auth?.uid,
            chat: chat,
            getAvatar: {
              try? await avatarManager.getAvatar(id: chat.avatarID)
            },
            getLastChatMessage: {
              try? await chatManager.getLastChatMessage(chatId: chat.id)
            }
          )
          .anyButton(.highlight, action: {
            onChatPressed(chat: chat)
          })
          .removeFirstAndLastListRowSeparators(index: index, count: chats.count)
          .removeListRowFormatting()
        }
      }
    } header: {
      Text("Chats")
    }
  }
  
  private func loadRecentAvatars() {
    logManager.trackEvent(event: Event.loadAvatarsStart)
    
    do {
      recentAvatars = try avatarManager.getRecentAvatars()
      logManager.trackEvent(event: Event.loadAvatarsSuccess(avatarCount: recentAvatars.count))
    } catch {
      logManager.trackEvent(event: Event.loadAvatarsFail(error: error))
    }
  }
  
  private func loadChats() async {
    logManager.trackEvent(event: Event.loadChatsStart)
    
    do {
      let uid = try authManager.getAuthId()
      chats = try await chatManager.getAllChats(userId: uid)
        .sortedByKeyPath(keyPath: \.dateModified, ascending: false)
      logManager.trackEvent(event: Event.loadChatsSuccess(chatsCount: chats.count))
    } catch {
      logManager.trackEvent(event: Event.loadChatsFail(error: error))
    }
  }
  
  private func onChatPressed(chat: ChatModel) {
    path.append(.chat(avatarId: chat.avatarID, chat: chat))
    logManager.trackEvent(event: Event.chatPressed(chat: chat))
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
    logManager.trackEvent(event: Event.avatarPressed(avatar: avatar))
  }
}

private extension ChatsView {
  private enum Event: LoggableEvent {
    case loadAvatarsStart
    case loadAvatarsSuccess(avatarCount: Int)
    case loadAvatarsFail(error: Error)
    
    case loadChatsStart
    case loadChatsSuccess(chatsCount: Int)
    case loadChatsFail(error: Error)
    
    case chatPressed(chat: ChatModel)
    
    case avatarPressed(avatar: AvatarModel)
    
    var eventName: String {
      switch self {
      case .loadAvatarsStart:     return "ChatsView_LoadAvatars_Start"
      case .loadAvatarsSuccess:   return "ChatsView_LoadAvatars_Success"
      case .loadAvatarsFail:      return "ChatsView_LoadAvatars_Fail"
        
      case .loadChatsStart:       return "ChatsView_LoadChats_Start"
      case .loadChatsSuccess:     return "ChatsView_LoadChats_Start"
      case .loadChatsFail:        return "ChatsView_LoadChats_Start"
        
      case .chatPressed:          return "ChatsView_Chat_Pressed"
        
      case .avatarPressed:        return "ChatsView_Avatar_Pressed"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .loadAvatarsSuccess(avatarCount: let avatarCount):
        return ["avatars_count": avatarCount]
      case .loadChatsSuccess(chatsCount: let chatsCount):
        return ["chats_count": chatsCount]
      case .chatPressed(chat: let chat):
        return chat.eventParameters
      case .avatarPressed(avatar: let avatar):
        return avatar.eventParameters
      case .loadAvatarsFail(error: let error), .loadChatsFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .loadAvatarsFail, .loadChatsFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}

#Preview {
  ChatsView()
    .environment(AuthManager(service: MockAuthService()))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(ChatManager(service: MockChatService()))
    .previewEnvironment()
}
