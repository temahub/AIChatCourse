//
//  ChatReportModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 29/5/25.
//

import Foundation
import IdentifiableByString

struct ChatReportModel: Codable, StringIdentifiable, Hashable {
  let id: String
  let chatId: String
  let userId: String  // reporting user
  let isActive: Bool
  let dateCreated: Date
  
  enum CodingKeys: String, CodingKey {
    case id
    case chatId = "chat_id"
    case userId = "user_id"
    case isActive = "is_active"
    case dateCreated = "date_created"
  }
  
  static func new(chatId: String, userId: String) -> Self {
    ChatReportModel(
      id: UUID().uuidString,
      chatId: chatId,
      userId: userId,
      isActive: true,
      dateCreated: .now
    )
  }
}
