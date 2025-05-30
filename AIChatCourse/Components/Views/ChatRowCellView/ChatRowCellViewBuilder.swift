//
//  ChatRowCellViewBuilder.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import SwiftUI

struct ChatRowCellViewBuilder: View {
  var currentUserId: String?
  var chat: ChatModel = .mock
  var getAvatar: () async -> AvatarModel?
  var getLastChatMessage: () async -> ChatMessageModel?
  
  @State private var avatar: AvatarModel?
  @State private var lastChatMessage: ChatMessageModel?
  
  @State private var didLoadAvatar: Bool = false
  @State private var didLoadChatMessage: Bool = false
  
  private var isLoading: Bool {
    !(didLoadAvatar && didLoadChatMessage)
  }
  
  private var hasNewChat: Bool {
    guard let lastChatMessage, let currentUserId else { return false }
    
    return !lastChatMessage.hasBeenSeenBy(userID: currentUserId)
  }
  
  private var subHeadline: String? {
    if isLoading {
      return "xx xxxxxxx xxxxxx xxxx."
    }
    
    if avatar == nil && lastChatMessage == nil {
      return "Error"
    }
    
    return lastChatMessage?.content?.message
  }
  
  var body: some View {
    ChatRowCellView(
      imageName: avatar?.profileImageName,
      headline: isLoading ? "xxx xxx xxx" : avatar?.name,
      subHeadline: subHeadline,
      hasNewChat: isLoading ? false : hasNewChat
    )
    .redacted(reason: isLoading ? .placeholder : [])
    .task {
      avatar = await getAvatar()
      didLoadAvatar = true
    }
    .task {
      lastChatMessage = await getLastChatMessage()
      didLoadChatMessage = true
    }
  }
}

#Preview {
  VStack {
    ChatRowCellViewBuilder(getAvatar: {
      try? await Task.sleep(for: .seconds(3))
      return .mock
    }, getLastChatMessage: {
      try? await Task.sleep(for: .seconds(5))
      return .mock
    })
    
    ChatRowCellViewBuilder(getAvatar: {
      .mock
    }, getLastChatMessage: {
      .mock
    })
    
    ChatRowCellViewBuilder(getAvatar: {
      nil
    }, getLastChatMessage: {
      nil
    })
  }
}
