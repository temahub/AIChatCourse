//
//  ChatMessageModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation
import IdentifiableByString

struct ChatMessageModel: Identifiable, StringIdentifiable, Sendable, Codable {
  let id: String
  let chatID: String
  let authorID: String?
  let content: AIChatModel?
  let seenByIds: [String]?
  let dateCreated: Date?
  
  init(
    id: String,
    chatID: String,
    authorID: String? = nil,
    content: AIChatModel? = nil,
    seenByIds: [String]? = nil,
    dateCreated: Date? = nil
  ) {
    self.id = id
    self.chatID = chatID
    self.authorID = authorID
    self.content = content
    self.seenByIds = seenByIds
    self.dateCreated = dateCreated
  }
  
  var dateCreatedCalculated: Date {
    dateCreated ?? .distantPast
  }
  
  func  hasBeenSeenBy(userID: String) -> Bool {
    guard let seenByIds else { return false }
    
    return seenByIds.contains(userID)
  }
  
  enum CodingKeys: String, CodingKey {
    case id
    case chatID = "chat_id"
    case authorID = "author_id"
    case content
    case seenByIds = "seen_by_ids"
    case dateCreated = "date_created"
  }
  
  static func newUserMessage(chatId: String, userId: String, message: AIChatModel) -> Self {
    ChatMessageModel(
      id: UUID().uuidString,
      chatID: chatId,
      authorID: userId,
      content: message,
      seenByIds: [userId],
      dateCreated: .now
    )
  }
  
  static func newAIMessage(chatId: String, avatarId: String, message: AIChatModel) -> Self {
    ChatMessageModel(
      id: UUID().uuidString,
      chatID: chatId,
      authorID: avatarId,
      content: message,
      seenByIds: [],
      dateCreated: .now
    )
  }
}

extension ChatMessageModel {
  var eventParameters: [String: Any] {
    var dict: [String: Any?] = [
      "message_\(CodingKeys.id.rawValue)": id,
      "message_\(CodingKeys.chatID.rawValue)": chatID,
      "message_\(CodingKeys.authorID.rawValue)": authorID,
      "message_\(CodingKeys.seenByIds.rawValue)": seenByIds?.sorted().joined(separator: ", "),
      "message_\(CodingKeys.dateCreated.rawValue)": dateCreated
    ]
    
    dict.merge(content?.eventParameters)
    return dict.compactMapValues({ $0 })
  }
}

extension ChatMessageModel {
  static var mock: Self {
    mocks[0]
  }
  
  static var mockMoreText: Self {
    mocks[3]
  }
  
  static var mocks: [Self] {
    [
      ChatMessageModel(
        id: "11111111-1111-1111-1111-111111111111",
        chatID: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
        authorID: UserAuthInfo.mock().uid,
        content: AIChatModel(role: .user, message: "Hello, how are you?"),
        seenByIds: ["33333333-3333-3333-3333-333333333333"],
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10, minute: 15)
      ),
      ChatMessageModel(
        id: "44444444-4444-4444-4444-444444444444",
        chatID: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb",
        authorID: AvatarModel.mock.id,
        content: AIChatModel(role: .assistant, message: "I'm doing well, thanks for asking!"),
        seenByIds: ["66666666-6666-6666-6666-666666666666", "77777777-7777-7777-7777-777777777777"],
        dateCreated: Date.from(year: 2023, month: 6, day: 10, hour: 8, minute: 45)
      ),
      ChatMessageModel(
        id: "88888888-8888-8888-8888-888888888888",
        chatID: "cccccccc-cccc-cccc-cccc-cccccccccccc",
        authorID: UserAuthInfo.mock().uid,
        content: AIChatModel(role: .user, message: "Anyone up for a game tonight?"),
        seenByIds: ["00000000-0000-0000-0000-000000000000"],
        dateCreated: Date.from(year: 2023, month: 7, day: 15, hour: 11, minute: 30)
      ),
      ChatMessageModel(
        id: "11111111-1111-1111-1111-111111111112",
        chatID: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
        authorID: AvatarModel.mock.id,
        content: AIChatModel(role: .assistant, message: "Sure, count me in!"),
        seenByIds: ["33333333-3333-3333-3333-333333333333"],
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10, minute: 16)
      ),
      ChatMessageModel(
        id: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
        chatID: "dddddddd-dddd-dddd-dddd-dddddddddddd",
        authorID: UserAuthInfo.mock().uid,
        content: AIChatModel(role: .user, message: "This is the sample text. This is the sample text. This is the sample text. This is the sample text. This is the sample text."),
        seenByIds: nil, // No one has seen the message yet
        dateCreated: Date.from(year: 2023, month: 8, day: 20, hour: 14)
      )
    ]
  }
}
