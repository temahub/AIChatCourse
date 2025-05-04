//
//  AvatarModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 30/4/25.
//

import Foundation

struct AvatarModel: Identifiable, Hashable {
  let id: UUID
  let name: String?
  let characterOption: CharacterOption?
  let characterAction: CharacterAction?
  let characterLocation: CharacterLocation?
  let profileImageName: String?
  let authorID: String?
  let dateCreated: Date?
  
  init(
    id: UUID = UUID(),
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

struct AvatarDescriptionBuilder {
  let characterOption: CharacterOption
  let characterAction: CharacterAction
  let characterLocation: CharacterLocation
  
  init(
    characterOption: CharacterOption,
    characterAction: CharacterAction,
    characterLocation: CharacterLocation
  ) {
    self.characterOption = characterOption
    self.characterAction = characterAction
    self.characterLocation = characterLocation
  }
  
  init(avatar: AvatarModel) {
    self.characterOption = avatar.characterOption ?? .default
    self.characterAction = avatar.characterAction ?? .default
    self.characterLocation = avatar.characterLocation ?? .default
  }
  
  var characterDescription: String {
    let prefix: String = characterOption.startsWithAVowel ? "An" : "A"
    return "\(prefix) \(characterOption.rawValue) that is \(characterAction.rawValue) in the \(characterLocation.rawValue)"
  }
}

enum CharacterOption: String, CaseIterable, Hashable {
  case man, woman, alien, cat, dog
  
  static var `default`: Self {
    .man
  }
  
  var startsWithAVowel: Bool {
    let caseName = String(describing: self)
    guard let first = caseName.first?.lowercased() else { return false }
    
    return "aeiou".contains(first)
  }
}

enum CharacterAction: String {
  case smiling, sitting, eating, drinking, walking, shopping, studying, working, relaxing, fighting, crying
  
  static var `default`: Self {
    .smiling
  }
}

enum CharacterLocation: String {
  case park, mall, museum, city, desert, forest, space
  
  static var `default`: Self {
    .park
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
