//
//  AvatarService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import SwiftUI

protocol RemoteAvatarService: Sendable {
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws
  func getAvatar(id: String) async throws -> AvatarModel
  func getFeaturedAvatars() async throws -> [AvatarModel]
  func getPopularAvatars() async throws -> [AvatarModel]
  func getAvatarsForCategory(category: CharacterOption) async throws -> [AvatarModel]
  func getAvatarsForAuthor(userId: String) async throws -> [AvatarModel]
  func incrementAvatarClickCount(id: String) async throws
  func removeAuthorIdFromAvatar(id: String) async throws
  func removeAuthorIdFromAllUserAvatars(userId: String) async throws
}
