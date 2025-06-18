//
//  ChatModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation
import IdentifiableByString

struct ChatModel: Identifiable, StringIdentifiable, Sendable, Codable, Hashable {
  let id: String
  let userID: String
  let avatarID: String
  let dateCreated: Date
  let dateModified: Date
  
  enum CodingKeys: String, CodingKey {
    case id
    case userID = "user_id"
    case avatarID = "avatar_id"
    case dateCreated = "date_created"
    case dateModified = "date_modified"
  }
  
  static func chatId(userId: String, avatarId: String) -> String {
    "\(userId)_\(avatarId)"
  }
  
  static func new(userId: String, avatarId: String) -> Self {
    ChatModel(
      id: chatId(userId: userId, avatarId: avatarId),
      userID: userId,
      avatarID: avatarId,
      dateCreated: .now,
      dateModified: .now
    )
  }
}

extension ChatModel {
  var eventParameters: [String: Any] {
    let dict: [String: Any?] = [
      "chat_\(CodingKeys.id.rawValue)": id,
      "chat_\(CodingKeys.userID.rawValue)": userID,
      "chat_\(CodingKeys.avatarID.rawValue)": avatarID,
      "chat_\(CodingKeys.dateCreated.rawValue)": dateCreated,
      "chat_\(CodingKeys.dateModified.rawValue)": dateModified
    ]
    
    return dict.compactMapValues({ $0 })
  }
}

extension ChatModel {
  static var mock: Self {
    mocks[0]
  }
  
  static var mocks: [Self] {
    [
      ChatModel(
        id: "11111111-1111-1111-1111-111111111111",
        userID: "22222222-2222-2222-2222-222222222222",
        avatarID: "mock_ava_1",
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10),
        dateModified: Date.from(year: 2023, month: 5, day: 2, hour: 14)
      ),
      ChatModel(
        id: "44444444-4444-4444-4444-444444444444",
        userID: "55555555-5555-5555-5555-555555555555",
        avatarID: "mock_ava_2",
        dateCreated: Date.from(year: 2023, month: 6, day: 10, hour: 8, minute: 30),
        dateModified: Date.from(year: 2023, month: 6, day: 10, hour: 15, minute: 45)
      ),
      ChatModel(
        id: "77777777-7777-7777-7777-777777777777",
        userID: "88888888-8888-8888-8888-888888888888",
        avatarID: "mock_ava_3",
        dateCreated: Date.from(year: 2023, month: 7, day: 15, hour: 9),
        dateModified: Date.from(year: 2023, month: 7, day: 16, hour: 18)
      ),
      ChatModel(
        id: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
        userID: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb",
        avatarID: "mock_ava_4",
        dateCreated: Date.from(year: 2023, month: 8, day: 20),
        dateModified: Date.from(year: 2023, month: 8, day: 21, hour: 12)
      )
    ]
  }
}
