//
//  AvatarManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI

@MainActor
@Observable
class AvatarManager {
  private let local: LocalAvatarPersistence
  private let remote: RemoteAvatarService
  
  init(remote: RemoteAvatarService, local: LocalAvatarPersistence = MockLocalAvatarPersistence()) {
    self.remote = remote
    self.local = local
  }
  
  func addRecentAvatar(avatar: AvatarModel) async throws {
    try local.addRecentAvatar(avatar: avatar)
    try await remote.incrementAvatarClickCount(id: avatar.id)
  }
  
  func getRecentAvatars() throws -> [AvatarModel] {
    try local.getRecentAvatars()
  }
  
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    try await remote.createAvatar(avatar: avatar, image: image)
  }
  
  func getAvatar(id: String) async throws -> AvatarModel {
    try await remote.getAvatar(id: id)
  }
  
  func getFeaturedAvatars() async throws -> [AvatarModel] {
    try await remote.getFeaturedAvatars()
  }
  
  func getPopularAvatars() async throws -> [AvatarModel] {
    try await remote.getPopularAvatars()
  }
  
  func getAvatarsForCategory(category: CharacterOption) async throws -> [AvatarModel] {
    try await remote.getAvatarsForCategory(category: category)
  }
  
  func getAvatarsForAuthor(userId: String) async throws -> [AvatarModel] {
    try await remote.getAvatarsForAuthor(userId: userId)
  }
  
  func removeAuthorIdFromAvatar(id: String) async throws {
    try await remote.removeAuthorIdFromAvatar(id: id)
  }
  
  func removeAuthorIdFromAllUserAvatars(userId: String) async throws {
    try await remote.removeAuthorIdFromAllUserAvatars(userId: userId)
  }
}
