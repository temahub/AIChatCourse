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
      .order(by: AvatarModel.CodingKeys.clickCount.rawValue, descending: true)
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
    // sorting on the Firebase server side, for 1-st time generate error, need to go to the url in error and switch ENABLED this func
      .order(by: AvatarModel.CodingKeys.dateCreated.rawValue, descending: true)
      .getAllDocuments()
    // sorting on the device
//      .sorted(by: { ($0.dateCreated ?? .distantPast) > ($1.dateCreated ?? .distantPast) })
  }
  
  func removeAuthorIdFromAvatar(id: String) async throws {
    try await collection.document(id).updateData([
      AvatarModel.CodingKeys.authorID.rawValue: NSNull()
    ])
  }
  
  func removeAuthorIdFromAllUserAvatars(userId: String) async throws {
    let avatars = try await getAvatarsForAuthor(userId: userId)
    
    try await withThrowingTaskGroup(of: Void.self) { group in
      for avatar in avatars {
        group.addTask {
          try await removeAuthorIdFromAvatar(id: avatar.id)
        }
      }
      
      try await group.waitForAll()
    }
  }
  
  func incrementAvatarClickCount(id: String) async throws {
    try await collection.document(id).updateData([
      AvatarModel.CodingKeys.clickCount.rawValue: FieldValue.increment(Int64(1))
    ])
  }
}
