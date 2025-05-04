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
        ForEach(chats) { chat in
          Text(chat.id.uuidString)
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
