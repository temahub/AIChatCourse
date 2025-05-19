//
//  AvatarAttributes.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import Foundation

enum CharacterOption: String, CaseIterable, Hashable, Codable {
  case man, woman, alien, cat, dog
  
  static var `default`: Self {
    .man
  }
  
  var plural: String {
    switch self {
    case .man:
      return "man"
    case .woman:
      return "women"
    case .alien:
      return "aliens"
    case .cat:
      return "cats"
    case .dog:
      return "dogs"
    }
  }
  
  var startsWithAVowel: Bool {
    let caseName = String(describing: self)
    guard let first = caseName.first?.lowercased() else { return false }
    
    return "aeiou".contains(first)
  }
}

enum CharacterAction: String, CaseIterable, Hashable, Codable {
  case smiling, sitting, eating, drinking, walking, shopping, studying, working, relaxing, fighting, crying
  
  static var `default`: Self {
    .smiling
  }
}

enum CharacterLocation: String, CaseIterable, Hashable, Codable {
  case park, mall, museum, city, desert, forest, space
  
  static var `default`: Self {
    .park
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
