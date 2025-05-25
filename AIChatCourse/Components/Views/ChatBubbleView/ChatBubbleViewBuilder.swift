//
//  ChatBubbleViewBuilder.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import SwiftUI

struct ChatBubbleViewBuilder: View {
  var message: ChatMessageModel = .mock
  var isCurrentUser: Bool = false
  var currentUserProfileColor: Color = .accent
  var imageName: String?
  var onImgaePressed: (() -> Void)?
  
  var body: some View {
    ChatBubbleView(
      text: message.content?.message ?? "",
      textColor: isCurrentUser ? .white : .primary,
      backgroundColor: isCurrentUser ? currentUserProfileColor : Color(uiColor: .systemGray6),
      showImage: !isCurrentUser,
      imageName: imageName,
      onImgaePressed: onImgaePressed
    )
    .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
    .padding(.leading, isCurrentUser ? 75 : 0)
    .padding(.trailing, isCurrentUser ? 0 : 75)
  }
}

#Preview {
  ScrollView {
    VStack(spacing: 24) {
      ChatBubbleViewBuilder()
      ChatBubbleViewBuilder(message: ChatMessageModel.mockMoreText, isCurrentUser: true, currentUserProfileColor: .green)
      ChatBubbleViewBuilder(message: ChatMessageModel.mockMoreText)
    }
    .padding(12)
  }
}
