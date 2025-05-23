//
//  LocalAvatarPersistence.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import Foundation

@MainActor
protocol LocalAvatarPersistence {
  func addRecentAvatar(avatar: AvatarModel) throws
  func getRecentAvatars() throws -> [AvatarModel]
}
