//
//  LocalAvatarPersistance.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import Foundation

@MainActor
protocol LocalAvatarPersistance {
  func addRecentAvatar(avatar: AvatarModel) throws
  func getRecentAvatars() throws -> [AvatarModel]
}
