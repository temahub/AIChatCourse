//
//  AvatarManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI
import FirebaseFirestore

protocol AvatarService: Sendable {
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws
}

@MainActor
@Observable
class AvatarManager {
  private let service: AvatarService
  
  init(service: AvatarService) {
    self.service = service
  }
  
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    try await service.createAvatar(avatar: avatar, image: image)
  }
}

struct FirebaseAvatarService: AvatarService {
  var collection: CollectionReference {
    Firestore.firestore().collection("avatars")
  }
  
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    // Upload the image
    let path = "avatars/\(avatar.id)"
    let url = try await FirebaseImageUploadService().uploadImage(image: image, path: path)
    
    // Update avatar image name
    var avatar = avatar
    avatar.updateProfileImage(imageName: url.absoluteString)
    
    // Upload the avatar
    try collection.document(avatar.id).setData(from: avatar, merge: true)
  }
}

struct MockAvatarService: AvatarService {
  func createAvatar(avatar: AvatarModel, image: UIImage) async throws {
    
  }
}
