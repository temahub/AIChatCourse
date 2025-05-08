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
  @State private var textFieldText: String = ""
  
  @State private var showChatSettings: Bool = false
  @State private var scrollPosition: String?
  
  var body: some View {
    VStack(spacing: 0) {
      scrollViewSection
      
      textFieldSection
    }
    .navigationBarTitleDisplayMode(.inline)
    .navigationTitle(avatar?.name ?? "Chat")
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
         Image(systemName: "ellipsis")
          .padding(8)
          .anyButton {
            onChatSettingsPressed()
          }
      }
    }
    .confirmationDialog(
      "What would you like to do?",
      isPresented: $showChatSettings) {
        Button("Report User / Chat", role: .destructive) {
          
        }
        Button("Delete Chat", role: .destructive) {
          
        }
      } message: {
        Text("What would you like to do?")
      }

  }
  
  private var scrollViewSection: some View {
    ScrollView {
      LazyVStack(spacing: 24) {
        ForEach(chatMessages) { message in
          let isCurrentUser = message.authorID == currentUser?.userId
          ChatBubbleViewBuilder(
            message: message,
            isCurrentUser: isCurrentUser,
            imageName: isCurrentUser ? nil : avatar?.profileImageName
          )
//          .id(message.id)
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
    ///
    /// for iOS 17+, but issues with animations
//    .defaultScrollAnchor(.bottom)
//    .scrollPosition(id: $scrollPosition)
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
  
  private func onSendMessagePressed() {
    guard let currentUser, !textFieldText.isEmpty else { return }
    let content = textFieldText
    
    let message = ChatMessageModel(
      id: UUID().uuidString,
      chatID: UUID().uuidString,
      authorID: currentUser.userId,
      content: content,
      seenByIds: nil,
      dateCreated: .now
    )
    
    chatMessages.append(message)
    
    scrollPosition = message.id
    
    textFieldText = ""
  }
  
  private func onChatSettingsPressed() {
    showChatSettings = true
  }
}

#Preview {
  NavigationStack {
    ChatVIew()
  }
}
