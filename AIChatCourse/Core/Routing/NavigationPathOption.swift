//
//  NavigationPathOption.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 10/5/25.
//

import SwiftUI

enum NavigationPathOption: Hashable {
  case chat(avatarId: String, chat: ChatModel?)
  case category(category: CharacterOption, imageName: String)
}

extension View {
  func navigationDestinationForCoreModul(path: Binding<[NavigationPathOption]>) -> some View {
    self
      .navigationDestination(for: NavigationPathOption.self) { newValue in
        switch newValue {
        case .chat(avatarId: let avatarId, chat: let chat):
          ChatVIew(chat: chat, avatarId: avatarId)
        case .category(category: let category, imageName: let imageName):
          CategoryListView(path: path, category: category, imageName: imageName)
        }
      }
  }
}
