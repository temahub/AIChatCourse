//
//  OpenAIService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI
import OpenAI // Paid option
import FirebaseFunctions

private typealias ChatCompletion = ChatQuery.ChatCompletionMessageParam
private typealias SystemMessage = ChatQuery.ChatCompletionMessageParam.SystemMessageParam
private typealias UserMessage = ChatQuery.ChatCompletionMessageParam.UserMessageParam
private typealias UserTextContent = ChatQuery.ChatCompletionMessageParam.UserMessageParam.Content
private typealias AssistantMessage = ChatQuery.ChatCompletionMessageParam.AssistantMessageParam

// Paid option
struct OpenAIService: AIService {
//  var openAI: OpenAI {
//    OpenAI(apiToken: Keys.openAI)
//  }
  var openAI: OpenAI {
    OpenAI(configuration: OpenAI.Configuration(
      token: Keys.openAI,
      host: "models.inference.ai.azure.com"
    ))
  }
  
  func generateImage(input: String) async throws -> UIImage {
    let query = ImagesQuery(
      prompt: input,
      model: .dall_e_2,
      n: 1,
//      quality: .hd,
      responseFormat: .b64_json,
      size: ._512,
//      style: .natural,
      user: nil
    )
    
    let result = try await openAI.images(query: query)
    
    guard let b64Json = result.data.first?.b64Json,
          let data = Data(base64Encoded: b64Json),
          let image = UIImage(data: data) else {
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
    
    guard let dict = response.data as? [String:Any],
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
  
  init(role: AIChatRole, message: String) {
    self.role = role
    self.message = message
  }
  
  init?(chat: ChatResult.Choice.Message) {
    self.role = AIChatRole(role: chat.role)
    
    if let text = chat.content {
      self.message = text
    } else {
      return nil
    }
  }
  
  enum CodingKeys: String, CodingKey {
    case role
    case message
  }
  
  fileprivate func toOpenAIModel() -> ChatCompletion? {
    switch role {
    case .system:
      return ChatCompletion.system(SystemMessage(content: message))
    case .user:
      return ChatCompletion.user(UserMessage(content: UserTextContent(string: message)))
    case .assistant:
      return ChatCompletion.assistant(AssistantMessage(content: message))
    case .tool:
      return nil
    }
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
  
  init(role: ChatQuery.ChatCompletionMessageParam.Role) {
    switch role {
    case .system:
      self = .system
    case .user:
      self = .user
    case .assistant:
      self = .assistant
    case .tool:
      self = .tool
    case .developer:
      self = .tool
    }
  }
  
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
  
  var openAIRole: ChatQuery.ChatCompletionMessageParam.Role {
    switch self {
    case .system:
      return .system
    case .user:
      return .user
    case .assistant:
      return .assistant
    case .tool:
      return .tool
    }
  }
}
