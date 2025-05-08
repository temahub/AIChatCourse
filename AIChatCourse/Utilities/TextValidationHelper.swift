//
//  TextValidationHelper.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import Foundation

struct TextValidationHelper {
  static func checkIfTextIsValid(text: String) throws {
    let minimumCharacterCount = 3
    
    guard text.count > minimumCharacterCount else {
      throw TextValidationError.notEnoughCharacters(min: minimumCharacterCount)
    }
    
    let badWords: [String] = [
      "shit", "bitch", "ass"
    ]
    
    if text.containsAny(of: badWords) {
      throw TextValidationError.hasBadWords
    }
    // success
  }
  
  enum TextValidationError: LocalizedError {
    case notEnoughCharacters(min: Int)
    case hasBadWords
    
    var errorDescription: String? {
      switch self {
      case .notEnoughCharacters(min: let min):
        "Please add at least \(min) characters."
      case .hasBadWords:
        "Bad word detected. Please rephrase your message."
      }
    }
  }
}
