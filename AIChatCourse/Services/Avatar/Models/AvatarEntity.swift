//
//  AvatarEntity.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import Foundation
import SwiftData

@Model
class AvatarEntity {
  @Attribute(.unique) var id: String
  var name: String?
  var characterOption: CharacterOption?
  var characterAction: CharacterAction?
  var characterLocation: CharacterLocation?
  var profileImageName: String?
  var authorID: String?
  var dateCreated: Date?
  var clickCount: Int?
  var dateAdded: Date
  
  init(from model: AvatarModel) {
    self.id = model.id
    self.name = model.name
    self.characterOption = model.characterOption
    self.characterAction = model.characterAction
    self.characterLocation = model.characterLocation
    self.profileImageName = model.profileImageName
    self.authorID = model.authorID
    self.dateCreated = model.dateCreated
    self.clickCount = model.clickCount
    self.dateAdded = .now
  }
  
  func toModel() -> AvatarModel {
    AvatarModel(
      id: id,
      name: name,
      characterOption: characterOption,
      characterAction: characterAction,
      characterLocation: characterLocation,
      profileImageName: profileImageName,
      authorID: authorID,
      dateCreated: dateCreated,
      clickCount: clickCount
    )
  }
}
