//
//  MockAvatarService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import SwiftUI

struct MockAvatarService: RemoteAvatarService {
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    
  }
  
  func getAvatar(id: String) async throws -> AvatarModel {
    try? await Task.sleep(for: .seconds(2))
    return AvatarModel.mock
  }
  
  func getFeaturedAvatars() async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(2))
    return AvatarModel.mocks.shuffled()
  }
  
  func getPopularAvatars() async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(3))
    return AvatarModel.mocks.shuffled()
  }
  
  func getAvatarsForCategory(category: CharacterOption) async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(2))
    return AvatarModel.mocks.shuffled()
  }
  
  func getAvatarsForAuthor(userId: String) async throws -> [AvatarModel] {
    try? await Task.sleep(for: .seconds(2))
    return AvatarModel.mocks.shuffled()
  }
  
  func incrementAvatarClickCount(id: String) async throws {
    
  }
}
