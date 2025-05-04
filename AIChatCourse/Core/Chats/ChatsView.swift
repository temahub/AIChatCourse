//
//  ChatsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ChatsView: View {
  @State private var chats: [ChatModel] = ChatModel.mocks
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(chats.indices, id: \.self) { index in
          let chat = chats[index]
          ChatRowCellViewBuilder(
            currentUserId: nil, // Add cuid
            chat: chat,
            getAvatar: {
              try? await Task.sleep(for: .seconds(1))
              return .mock
            },
            getLastChatMessage: {
              try? await Task.sleep(for: .seconds(2))
              return .mock
            }
          )
          .anyButton(.highlight, action: {
            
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
    }
  }
}

#Preview {
  ChatsView()
}
