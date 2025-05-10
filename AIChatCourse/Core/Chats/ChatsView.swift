//
//  ChatsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ChatsView: View {
  @State private var chats: [ChatModel] = ChatModel.mocks
  @State private var recentAvatars: [AvatarModel] = AvatarModel.mocks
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
                
                Text(avatar.name ?? "")
                  .font(.caption)
                  .foregroundStyle(.secondary)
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
            currentUserId: nil, // Add cuid
            chat: chat,
            getAvatar: {
              try? await Task.sleep(for: .seconds(1))
              return AvatarModel.mocks.randomElement()!
            },
            getLastChatMessage: {
              try? await Task.sleep(for: .seconds(2))
              return ChatMessageModel.mocks.randomElement()!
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
  
  private func onChatPressed(chat: ChatModel) {
    path.append(.chat(avatarId: chat.avatarID))
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id))
  }
}

#Preview {
  ChatsView()
}
