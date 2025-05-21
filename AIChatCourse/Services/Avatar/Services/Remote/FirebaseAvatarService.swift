//
//  FirebaseAvatarService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import SwiftUI
import FirebaseFirestore

struct FirebaseAvatarService: RemoteAvatarService {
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
  
  func getAvatar(id: String) async throws -> AvatarModel {
    try await collection.getDocument(id: id)
  }
  
  func getFeaturedAvatars() async throws -> [AvatarModel] {
    try await collection
      .limit(to: 50)
      .getAllDocuments()
      .shuffled()
      .first(upTo: 5) ?? []
  }
  
  func getPopularAvatars() async throws -> [AvatarModel] {
    try await collection
      .limit(to: 200)
      .getAllDocuments()
  }
  
  func getAvatarsForCategory(category: CharacterOption) async throws -> [AvatarModel] {
    try await collection
      .whereField(AvatarModel.CodingKeys.characterOption.rawValue, isEqualTo: category.rawValue)
      .limit(to: 200)
      .getAllDocuments()
  }
  
  func getAvatarsForAuthor(userId: String) async throws -> [AvatarModel] {
    try await collection
      .whereField(AvatarModel.CodingKeys.authorID.rawValue, isEqualTo: userId)
      .getAllDocuments()
  }
}
