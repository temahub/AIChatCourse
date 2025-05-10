//
//  ChatsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ChatsView: View {
  @State private var chats: [ChatModel] = ChatModel.mocks
  @State private var path: [NavigationPathOption] = []
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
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
          .removeListRowFormatting()
          // Hide the top divider for the first row.
          .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
          // Hide the bottom divider for the last row.
          .listRowSeparator(index == chats.count - 1 ? .hidden : .automatic, edges: .bottom)
        }
      }
      .navigationTitle("Chats")
      .listStyle(.plain)
      .navigationDestinationForCoreModul(path: $path)
    }
  }
  
  private func onChatPressed(chat: ChatModel) {
    path.append(.chat(avatarId: chat.avatarID))
  }
}

#Preview {
  ChatsView()
}
