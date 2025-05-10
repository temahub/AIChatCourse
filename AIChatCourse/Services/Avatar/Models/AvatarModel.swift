//
//  AvatarModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 30/4/25.
//

import Foundation

struct AvatarModel: Identifiable, Hashable {
  let id: String
  let name: String?
  let characterOption: CharacterOption?
  let characterAction: CharacterAction?
  let characterLocation: CharacterLocation?
  let profileImageName: String?
  let authorID: String?
  let dateCreated: Date?
  
  init(
    id: String = UUID().uuidString,
    name: String? = nil,
    characterOption: CharacterOption? = nil,
    characterAction: CharacterAction? = nil,
    characterLocation: CharacterLocation? = nil,
    profileImageName: String? = nil,
    authorID: String? = nil,
    dateCreated: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.characterOption = characterOption
    self.characterAction = characterAction
    self.characterLocation = characterLocation
    self.profileImageName = profileImageName
    self.authorID = authorID
    self.dateCreated = dateCreated
  }
  
  var characterDescription: String {
    AvatarDescriptionBuilder(avatar: self).characterDescription
  }
}

/// Mocks of AvatarModel
extension AvatarModel {
  static var mock: AvatarModel {
    mocks[0]
  }
  
  static var mocks: [AvatarModel] {
    [
      AvatarModel(
        name: "Alpha",
        characterOption: .alien,
        characterAction: .smiling,
        characterLocation: .park,
        profileImageName: Constants.randomImage,
        authorID: UUID().uuidString,
        dateCreated: .now
      ),
      
      AvatarModel(
        name: "Beta",
        characterOption: .dog,
        characterAction: .eating,
        characterLocation: .forest,
        profileImageName: Constants.randomImage,
        authorID: UUID().uuidString,
        dateCreated: .now
      ),
      
      AvatarModel(
        name: "Gamma",
        characterOption: .cat,
        characterAction: .drinking,
        characterLocation: .museum,
        profileImageName: Constants.randomImage,
        authorID: UUID().uuidString,
        dateCreated: .now
      ),
      
      AvatarModel(
        name: "Delta",
        characterOption: .woman,
        characterAction: .shopping,
        characterLocation: .park,
        profileImageName: Constants.randomImage,
        authorID: UUID().uuidString,
        dateCreated: .now
      )
    ]
  }
}
