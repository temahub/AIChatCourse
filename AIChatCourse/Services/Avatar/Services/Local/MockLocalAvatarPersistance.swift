//
//  MockLocalAvatarPersistance.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import Foundation

@MainActor
struct MockLocalAvatarPersistance: LocalAvatarPersistance {
  func addRecentAvatar(avatar: AvatarModel) throws {
    
  }
  
  func getRecentAvatars() throws -> [AvatarModel] {
    AvatarModel.mocks.shuffled()
  }
}
