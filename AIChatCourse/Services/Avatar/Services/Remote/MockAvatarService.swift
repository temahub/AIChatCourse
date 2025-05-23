//
//  MockAvatarService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import SwiftUI

struct MockAvatarService: RemoteAvatarService {
  let avatars: [AvatarModel]
  let delay: Double
  let showError: Bool
  
  init(avatars: [AvatarModel] = AvatarModel.mocks, delay: Double = 0.0, showError: Bool = false) {
    self.avatars = avatars
    self.delay = delay
    self.showError = showError
  }
  
  private func tryShowError() throws {
    if showError {
      throw URLError(.unknown)
    }
  }
  
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    try tryShowError()
  }
  
  func getAvatar(id: String) async throws -> AvatarModel {
    try tryShowError()
    guard let avatar = avatars.first(where: { $0.id == id }) else {
      throw URLError(.noPermissionsToReadFile)
    }
    
    try? await Task.sleep(for: .seconds(delay))
    return avatar
  }
  
  func getFeaturedAvatars() async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return avatars.shuffled()
  }
  
  func getPopularAvatars() async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return avatars.shuffled()
  }
  
  func getAvatarsForCategory(category: CharacterOption) async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return avatars.shuffled()
  }
  
  func getAvatarsForAuthor(userId: String) async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return avatars.shuffled()
  }
  
  func removeAuthorIdFromAvatar(id: String) async throws {
    
  }
  
  func removeAuthorIdFromAllUserAvatars(userId: String) async throws {
    
  }
  
  func incrementAvatarClickCount(id: String) async throws { }
}
