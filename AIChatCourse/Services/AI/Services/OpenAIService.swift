//
//  OpenAIService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI
import FirebaseFunctions

// Paid option
struct OpenAIService: AIService {
  func generateImage(input: String) async throws -> UIImage {
    let response = try await Functions.functions().httpsCallable("generateGeminiImage").call([
      "input": input
    ])
    
    print("response is here!")
    
    // Extract the base64 string from the response dictionary
    guard let dict = response.data as? [String: Any],
          let base64String = dict["data"] as? String else {
      throw OpenAIError.invalidResponse
    }
    
    // If your base64 string has a prefix like "data:image/png;base64,", remove it
    let cleanedBase64String: String
    if let commaIndex = base64String.firstIndex(of: ",") {
      cleanedBase64String = String(base64String[base64String.index(after: commaIndex)...])
    } else {
      cleanedBase64String = base64String
    }
    
    // Convert base64 string to Data
    guard let imageData = Data(base64Encoded: cleanedBase64String, options: .ignoreUnknownCharacters),
          let image = UIImage(data: imageData) else {
      throw OpenAIError.invalidResponse
    }
    
    return image
  }
  
  func generateText(chats: [AIChatModel]) async throws -> AIChatModel {
//    let messages = chats.compactMap({ $0.toOpenAIModel() })
    let messages = chats.compactMap { chat in
      let role = chat.role.rawValue
      let content = chat.message
      return [
        "role": role,
        "content": content
      ]
    }
    
    let response = try await Functions.functions().httpsCallable("generateOpenAIText").call([
      "messages": messages
    ])
    
    guard let dict = response.data as? [String: Any],
          let roleString = dict["role"] as? String,
          let role = AIChatRole(rawValue: roleString),
          let content = dict["content"] as? String else {
      throw OpenAIError.invalidResponse
    }
    
    return AIChatModel(role: role, message: content)
  }
  
  enum OpenAIError: LocalizedError {
    case invalidResponse
  }
}

struct AIChatModel: Sendable, Codable {
  let role: AIChatRole
  let message: String
  
//  init(role: AIChatRole, message: String) {
//    self.role = role
//    self.message = message
//  }
  
  enum CodingKeys: String, CodingKey {
    case role
    case message
  }
}

extension AIChatModel {
  var eventParameters: [String: Any] {
    let dict: [String: Any?] = [
      "aichat_\(CodingKeys.role.rawValue)": role.rawValue,
      "aichat_\(CodingKeys.message.rawValue)": message
    ]
    
    return dict.compactMapValues({ $0 })
  }
}

enum AIChatRole: String, Sendable, Codable {
  case system, user, assistant, tool
  
  init(role: String) {
    if role == "system" {
      self = .system
    } else if role == "user" {
      self = .user
    } else if role == "assistant" {
      self = .assistant
    } else {
      self = .tool
    }
  }
}
