//
//  ChatVIew.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import SwiftUI

struct ChatVIew: View {
  @State private var chatMessages: [ChatMessageModel] = ChatMessageModel.mocks
  @State private var avatar: AvatarModel? = .mock
  @State private var currentUser: UserModel? = .mock
  
  var body: some View {
    VStack(spacing: 0) {
      ScrollView {
        LazyVStack(spacing: 24) {
          ForEach(chatMessages) { message in
            let isCurrentUser = message.authorID == currentUser?.userId
            ChatBubbleViewBuilder(
              message: message,
              isCurrentUser: isCurrentUser,
              imageName: isCurrentUser ? nil : avatar?.profileImageName
            )
          }
        }
        .frame(maxWidth: .infinity)
        .padding(8)
      }
      
      Rectangle()
        .frame(height: 50)
    }
    .navigationBarTitleDisplayMode(.inline)
    .navigationTitle(avatar?.name ?? "Chat")
  }
}

#Preview {
  NavigationStack {
    ChatVIew()
  }
}
